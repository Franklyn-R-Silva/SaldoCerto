// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/logging/app_logger.dart';
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/outbox_op.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// The on-device store, or null where offline persistence is unavailable
/// (web, and tests that don't opt in). Overridden in `main()` on mobile after
/// [LocalStore.open]. Repositories treat null as "online-only, talk straight to
/// Supabase".
final localStoreProvider = Provider<LocalStore?>((ref) => null);

/// Result of a [SyncEngine.sync] run, for surfacing progress/errors in the UI.
class SyncOutcome {
  const SyncOutcome({required this.pending, this.error});

  /// Ops still queued afterwards (>0 means the flush stopped early).
  final int pending;

  /// The error that halted the flush, if any.
  final Object? error;
}

/// Applies a single row-level [op] against Supabase.
///
/// The one place that maps an [OutboxOp] onto a Supabase call, shared by the
/// [SyncEngine] (draining the queue) and the [OfflineGateway] (pushing a fresh
/// write immediately while online), so both stay byte-for-byte consistent.
Future<void> applyOutboxOp(SupabaseClient client, OutboxOp op) async {
  switch (op.kind) {
    case OpKind.insert:
      // The insert may already be on the server (the request landed but the
      // response was lost, so it was queued). A plain insert would fail on the
      // duplicate id on every replay and block the whole queue behind it.
      await client.from(op.entity).upsert(op.payload!, onConflict: 'id', ignoreDuplicates: true);
    case OpKind.update:
      await client.from(op.entity).update(op.payload!).eq('id', op.id);
    case OpKind.delete:
      await client.from(op.entity).delete().eq('id', op.id);
  }
}

/// Replays queued mutations to Supabase and refreshes the local mirror.
///
/// Generic by design: because every table shares the same RLS shape
/// (`user_id`/`id` scoping, `id` primary key), one insert/update/delete replay
/// path and one per-table pull cover all entities.
class SyncEngine {
  SyncEngine(this._client, this._store);

  final SupabaseClient _client;
  final LocalStore _store;

  /// Push pending ops, then pull fresh server state. No-op if signed out.
  Future<SyncOutcome> sync() async {
    final user = _client.auth.currentUser;
    if (user == null) {
      return const SyncOutcome(pending: 0);
    }
    final flush = await flushOutbox();
    // Only pull once the queue is fully drained, so a full-table refresh never
    // clobbers rows that still have unsynced local edits.
    if (flush.pending == 0) {
      await pull(user.id);
    }
    return flush;
  }

  /// Replays queued mutations in order. Stops at the first failure and leaves
  /// that op (and everything after it) queued, preserving order for next time.
  Future<SyncOutcome> flushOutbox() async {
    final ops = await _store.pendingOps();
    var pushed = 0;
    for (final op in ops) {
      try {
        await _apply(op);
        await _store.removeOp(op.seq);
        pushed++;
      } catch (e) {
        log.w('Sync interrompido no op ${op.seq} (${op.entity}): $e');
        return SyncOutcome(pending: ops.length - pushed, error: e);
      }
    }
    return const SyncOutcome(pending: 0);
  }

  Future<void> _apply(OutboxOp op) => applyOutboxOp(_client, op);

  /// Refreshes every mirrored table from the server for [userId], preserving
  /// any rows still referenced by pending ops.
  Future<void> pull(String userId) async {
    for (final entity in kOfflineEntities) {
      try {
        // Company-shared tables have no user column: RLS already scopes the
        // select to the companies this user belongs to. User-owned tables filter
        // by their user column. Either way the mirror is stored under [userId].
        final rows = entity.companyScoped
            ? await _client.from(entity.table).select()
            : await _client.from(entity.table).select().eq(entity.userColumn, userId);
        final docs = rows.cast<Map<String, dynamic>>();
        final protected = await _store.pendingIds(entity.table);
        await _store.replaceEntity(entity.table, userId, docs, idOf: (d) => d['id'] as String, protectedIds: protected);
      } catch (e) {
        // A single table failing (e.g. a not-yet-applied migration) must not
        // abort the whole pull; the rest still refresh.
        log.w('Pull de ${entity.table} falhou: $e');
      }
    }
  }
}

/// The shared sync engine, or null when there is no local store (web/tests).
final syncEngineProvider = Provider<SyncEngine?>((ref) {
  final store = ref.watch(localStoreProvider);
  if (store == null) return null;
  return SyncEngine(ref.watch(supabaseClientProvider), store);
});
