// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/error/failure.dart';
import 'package:saldocerto/core/logging/app_logger.dart';
import 'package:saldocerto/core/offline/connectivity_provider.dart';
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/outbox_op.dart';
import 'package:saldocerto/core/offline/sync_controller.dart';
import 'package:saldocerto/core/offline/sync_engine.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// Repository-facing offline policy — the single place that decides, per call,
/// whether a read/write hits Supabase, serves the local mirror, or is queued
/// for later replay.
///
/// Repositories never touch [LocalStore]/[SyncEngine] directly; they route
/// through this gateway. When there is no local store (web, or tests that don't
/// opt in) it degrades to a thin pass-through: everything goes straight to
/// Supabase and errors surface as usual.
///
/// Write model: every insert carries a **client-generated `id`** so the local
/// mirror and the server row always agree. Postgres columns default to
/// `gen_random_uuid()` but happily accept a supplied uuid, so the online and
/// offline paths produce identical rows.
class OfflineGateway {
  OfflineGateway(this._client, this._store, {required this.online, this.onQueued});

  final SupabaseClient _client;

  /// The on-device mirror + outbox, or null where offline persistence is
  /// unavailable (web/tests) — then this gateway is a pass-through.
  final LocalStore? _store;

  /// Coarse OS reachability (see [connectivityProvider]). A fast path only:
  /// writes still fall back to the queue on any network error even when this is
  /// true, and reads still fall back to the mirror on a network [Failure].
  final bool online;

  /// Fired whenever a mutation changes the local outbox — a write got queued
  /// (offline or on a transient network error) or a pending insert was
  /// cancelled. Lets the sync controller refresh its pending count and, when
  /// online, push right away. Never fired on the online-success path (nothing
  /// is queued then), so a normal online write costs no extra sync.
  final void Function()? onQueued;

  static const _uuid = Uuid();

  bool get isOfflineCapable => _store != null;

  bool _isOffline(Failure f) => !online || f.code == FailureCode.network;

  /// Cached docs of [entity] for [userId] (empty when there is no mirror). The
  /// caller filters and sorts these to match its remote query before mapping.
  Future<List<Map<String, dynamic>>> cachedDocs(String entity, String userId) async {
    final store = _store;
    if (store == null) return const [];
    return store.allDocs(entity, userId);
  }

  // ---------------------------------------------------------------------------
  // Reads
  // ---------------------------------------------------------------------------

  /// Fetches a list, keeping the mirror warm.
  ///
  /// Runs [remote]; on success mirrors every row (keyed by [idOf]) and returns
  /// it mapped. If the call fails with a *network* error and a mirror exists,
  /// returns [cached] (already filtered/sorted by the caller) instead. Any
  /// non-network failure (RLS, bad request…) is rethrown so real problems are
  /// never masked by stale data.
  Future<List<T>> readList<T>({
    required String entity,
    required String userId,
    required Future<List<Map<String, dynamic>>> Function() remote,
    required Future<List<Map<String, dynamic>>> Function() cached,
    required T Function(Map<String, dynamic>) fromMap,
    required String Function(Map<String, dynamic>) idOf,
  }) async {
    final store = _store;
    if (store == null) {
      try {
        return (await remote()).map(fromMap).toList();
      } catch (e) {
        throw mapError(e);
      }
    }
    try {
      final rows = await remote();
      final pending = await store.pendingIds(entity);
      if (pending.isEmpty) {
        await store.putRecords(entity, userId, rows, idOf: idOf);
        return rows.map(fromMap).toList();
      }
      // Rows with queued ops keep their local version (an insert the server
      // hasn't seen, an edit, a delete tombstone): the server copy is stale for
      // them. Mirror the rest and serve the merged cache.
      await store.putRecords(entity, userId, [for (final r in rows) if (!pending.contains(idOf(r))) r], idOf: idOf);
      return (await cached()).map(fromMap).toList();
    } catch (e) {
      final failure = mapError(e);
      if (!_isOffline(failure)) throw failure;
      log.i('$entity: offline — servindo cache local.');
      return (await cached()).map(fromMap).toList();
    }
  }

  /// Fetches a single row `(entity, id)`, mirroring it on success and serving
  /// the cached copy on a network error. Rethrows the offline failure when
  /// nothing is cached yet (there's nothing to fall back to).
  Future<T> readOne<T>({
    required String entity,
    required String userId,
    required String id,
    required Future<Map<String, dynamic>> Function() remote,
    required T Function(Map<String, dynamic>) fromMap,
  }) async {
    final store = _store;
    if (store == null) {
      try {
        return fromMap(await remote());
      } catch (e) {
        throw mapError(e);
      }
    }
    try {
      final row = await remote();
      await store.putRecord(entity, id, userId, row);
      return fromMap(row);
    } catch (e) {
      final failure = mapError(e);
      if (!_isOffline(failure)) throw failure;
      final doc = await store.doc(entity, id);
      if (doc == null) throw failure;
      log.i('$entity/$id: offline — servindo cache local.');
      return fromMap(doc);
    }
  }

  // ---------------------------------------------------------------------------
  // Writes
  // ---------------------------------------------------------------------------

  /// Inserts [row] into [entity]; returns the assigned `id`.
  ///
  /// Online: inserts remotely, then mirrors the row. If the insert fails with a
  /// network error, the row is mirrored and queued for replay instead (the
  /// write "succeeds" locally). Offline: straight to mirror + queue.
  Future<String> insert(String entity, String userId, Map<String, dynamic> row) async {
    final withId = {...row, 'id': row['id'] ?? _uuid.v4()};
    await insertMany(entity, userId, [withId]);
    return withId['id'] as String;
  }

  /// Inserts several rows of [entity] at once (installment plans, transfer
  /// legs). Each row is stamped with an `id` if it lacks one. Online it's a
  /// single batch call; offline (or on network failure) each row becomes its
  /// own queued op so replay stays row-at-a-time.
  Future<void> insertMany(String entity, String userId, List<Map<String, dynamic>> rows) async {
    final stamped = [
      for (final r in rows) {...r, 'id': r['id'] ?? _uuid.v4()},
    ];
    final store = _store;
    if (store == null) {
      try {
        await _client.from(entity).insert(stamped);
      } catch (e) {
        throw mapError(e);
      }
      return;
    }

    Future<void> queueAndMirror() async {
      for (final r in stamped) {
        await store.enqueue(entity, OpKind.insert, r['id'] as String, r);
        await store.putRecord(entity, r['id'] as String, userId, r);
      }
      onQueued?.call();
    }

    if (!online) {
      await queueAndMirror();
      return;
    }
    try {
      await _client.from(entity).insert(stamped);
      for (final r in stamped) {
        await store.putRecord(entity, r['id'] as String, userId, r);
      }
    } catch (e) {
      final failure = mapError(e);
      if (!_isOffline(failure)) throw failure;
      await queueAndMirror();
    }
  }

  /// Applies a partial [patch] to `(entity, id)`. Mirror is kept via a
  /// read-merge-write so the cached doc reflects the edit even offline.
  Future<void> update(String entity, String userId, String id, Map<String, dynamic> patch) async {
    final store = _store;
    if (store == null) {
      try {
        await _client.from(entity).update(patch).eq('id', id);
      } catch (e) {
        throw mapError(e);
      }
      return;
    }

    Future<void> queueAndMirror() async {
      await store.enqueue(entity, OpKind.update, id, patch);
      final existing = await store.doc(entity, id) ?? {'id': id};
      await store.putRecord(entity, id, userId, {...existing, ...patch});
      onQueued?.call();
    }

    // A row with queued ops goes behind them: sent now, the patch could hit a
    // row whose insert hasn't reached the server (0 rows, no error) or be
    // overwritten when an older queued patch replays.
    if (!online || (await store.pendingIds(entity)).contains(id)) {
      await queueAndMirror();
      return;
    }
    try {
      await _client.from(entity).update(patch).eq('id', id);
      final existing = await store.doc(entity, id) ?? {'id': id};
      await store.putRecord(entity, id, userId, {...existing, ...patch});
    } catch (e) {
      final failure = mapError(e);
      if (!_isOffline(failure)) throw failure;
      await queueAndMirror();
    }
  }

  /// Deletes a single row by [id].
  ///
  /// If the row still has an *unsynced* insert queued, that op is dropped and
  /// the mirror row removed — the row never reached the server, so no delete is
  /// needed. Otherwise: online, delete remotely and drop the mirror row; on
  /// network failure (or offline) tombstone the mirror row and queue the delete.
  Future<void> delete(String entity, String id) async {
    final store = _store;
    if (store == null) {
      try {
        await _client.from(entity).delete().eq('id', id);
      } catch (e) {
        throw mapError(e);
      }
      return;
    }

    if (await store.cancelPendingInsert(entity, id)) {
      await store.removeRecord(entity, id);
      onQueued?.call();
      return;
    }

    Future<void> queueAndTombstone() async {
      await store.enqueue(entity, OpKind.delete, id, null);
      await store.markDeleted(entity, id);
      onQueued?.call();
    }

    if (!online) {
      await queueAndTombstone();
      return;
    }
    try {
      await _client.from(entity).delete().eq('id', id);
      await store.removeRecord(entity, id);
    } catch (e) {
      final failure = mapError(e);
      if (!_isOffline(failure)) throw failure;
      await queueAndTombstone();
    }
  }

  /// Deletes every row of [entity] where [column] equals [value] (group deletes:
  /// installment plans, transfer pairs). Offline the member ids come from the
  /// mirror, so each becomes its own queued delete.
  Future<void> deleteBy(String entity, String userId, String column, Object? value) async {
    final store = _store;
    if (store == null) {
      try {
        await _client.from(entity).delete().eq(column, value!);
      } catch (e) {
        throw mapError(e);
      }
      return;
    }

    final members = await store.docsWhere(entity, userId, column, value);

    Future<void> queueAndTombstone() async {
      for (final m in members) {
        await delete(entity, m['id'] as String);
      }
    }

    // Members with queued ops (e.g. a plan whose inserts are still queued) are
    // handled row by row, so their queued inserts are cancelled, not replayed.
    final pending = await store.pendingIds(entity);
    if (!online || members.any((m) => pending.contains(m['id']))) {
      await queueAndTombstone();
      return;
    }
    try {
      await _client.from(entity).delete().eq(column, value!);
      for (final m in members) {
        await store.removeRecord(entity, m['id'] as String);
      }
    } catch (e) {
      final failure = mapError(e);
      if (!_isOffline(failure)) throw failure;
      await queueAndTombstone();
    }
  }
}

/// The shared gateway. Repositories watch this instead of the raw Supabase
/// client so their reads/writes get the offline policy for free.
final offlineGatewayProvider = Provider<OfflineGateway>((ref) {
  return OfflineGateway(
    ref.watch(supabaseClientProvider),
    ref.watch(localStoreProvider),
    online: ref.watch(isOnlineProvider),
    // Read lazily (not watched) so there's no build-time edge to the sync
    // controller — avoids a provider cycle while still notifying it at runtime.
    onQueued: () => ref.read(syncControllerProvider.notifier).onLocalChange(),
  );
});
