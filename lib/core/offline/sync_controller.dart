// Dart imports:
import 'dart:async';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../logging/app_logger.dart';
import '../supabase/supabase_providers.dart';
import 'connectivity_provider.dart';
import 'sync_engine.dart';

/// A snapshot of the background sync, for the offline banner.
class SyncState {
  const SyncState({
    this.syncing = false,
    this.pending = 0,
    this.lastError,
  });

  /// A flush/pull is currently running.
  final bool syncing;

  /// Mutations still queued locally (unsynced). >0 means "changes pending".
  final int pending;

  /// The error that halted the last flush, if any (cleared on success).
  final Object? lastError;

  /// Sentinel distinguishing "argument omitted" from an explicit `null`, so
  /// [copyWith] can both preserve and clear [lastError].
  static const _keep = Object();

  SyncState copyWith({
    bool? syncing,
    int? pending,
    Object? lastError = _keep,
  }) =>
      SyncState(
        syncing: syncing ?? this.syncing,
        pending: pending ?? this.pending,
        lastError: identical(lastError, _keep) ? this.lastError : lastError,
      );
}

/// Drives the offline sync lifecycle: flushes the outbox and refreshes the
/// mirror on login and whenever connectivity returns, and wipes the local cache
/// on sign-out so different accounts never share a device's data.
///
/// Riverpod providers are lazy, so this must be *watched* somewhere always-alive
/// while signed in (the app does so in `MainShell`) for its triggers to run.
class SyncController extends Notifier<SyncState> {
  bool _wasOnline = true;

  /// Set when a write is queued while a flush is already running, so [sync]
  /// drains again afterwards instead of leaving the new op stuck.
  bool _dirty = false;

  /// The in-flight sign-out wipe, if any. A fast log-out → log-in fires
  /// `signedOut` then `signedIn` back-to-back; without this the new account's
  /// [sync] (pull) could race the old account's [_wipe] and either be clobbered
  /// by it or replay the previous account's outbox. The sign-in path awaits this
  /// so the cache is guaranteed empty before the new account is pulled.
  Future<void>? _wipeFuture;

  @override
  SyncState build() {
    final engine = ref.watch(syncEngineProvider);
    // No local store (web/tests): offline sync is a no-op.
    if (engine == null) return const SyncState();

    // Kick a sync when the OS network comes back (false/unknown → online).
    ref.listen<AsyncValue<bool>>(connectivityProvider, (_, next) {
      final online = next.asData?.value ?? true;
      final cameOnline = online && !_wasOnline;
      _wasOnline = online;
      if (cameOnline) unawaited(sync());
    });

    // React to auth changes: sync on sign-in, wipe the cache on sign-out.
    ref.listen<AsyncValue<AuthState>>(authStateChangesProvider, (_, next) {
      final event = next.asData?.value.event;
      if (event == AuthChangeEvent.signedIn ||
          event == AuthChangeEvent.initialSession) {
        unawaited(_syncAfterWipe());
      } else if (event == AuthChangeEvent.signedOut) {
        _wipeFuture = _wipe();
        unawaited(_wipeFuture);
      }
    });

    // Best-effort initial sync. Deferred to a microtask so it runs AFTER build()
    // returns — `sync()` reads `state` synchronously, which throws "uninitialized
    // provider" (Riverpod 3) if run during build.
    unawaited(Future.microtask(sync));
    return const SyncState();
  }

  /// Called by the [OfflineGateway] after a write changed the local outbox.
  /// Refreshes the pending badge immediately and, when online, pushes the queued
  /// change straight away (rather than waiting for the next reconnect).
  Future<void> onLocalChange() async {
    await _refreshPending();
    if (ref.read(connectivityProvider).asData?.value ?? true) {
      unawaited(sync());
    }
  }

  /// Recounts queued ops into [state], preserving any standing sync error.
  Future<void> _refreshPending() async {
    final store = ref.read(localStoreProvider);
    if (store == null) return;
    final pending = await store.pendingCount();
    state = SyncState(
      syncing: state.syncing,
      pending: pending,
      lastError: state.lastError,
    );
  }

  /// Waits for any in-flight sign-out wipe to finish, then syncs — so a fast
  /// log-out → log-in never pulls the new account into a cache the previous
  /// account's wipe is still clearing (or replays its outbox).
  Future<void> _syncAfterWipe() async {
    try {
      await _wipeFuture;
    } catch (_) {
      // [LocalStore.wipe] already logs any failure; sync regardless.
    }
    await sync();
  }

  /// Flushes the outbox and refreshes the mirror, updating [state] as it goes.
  /// Serialised: a concurrent call marks the run dirty so it drains again
  /// afterwards (a write queued mid-flush is never left stuck).
  Future<void> sync() async {
    final engine = ref.read(syncEngineProvider);
    if (engine == null) return;
    if (state.syncing) {
      _dirty = true;
      return;
    }

    state = state.copyWith(syncing: true);
    try {
      _dirty = false;
      var outcome = await engine.sync();
      // Drain again if a write landed while we were flushing.
      while (_dirty) {
        _dirty = false;
        outcome = await engine.sync();
      }
      state = SyncState(
        syncing: false,
        pending: outcome.pending,
        lastError: outcome.error,
      );
    } catch (e) {
      log.w('Sync falhou: $e');
      _dirty = false;
      // Re-read the real queue depth so the badge stays accurate after a failure.
      final store = ref.read(localStoreProvider);
      final pending = store == null ? 0 : await store.pendingCount();
      state = SyncState(syncing: false, pending: pending, lastError: e);
    }
  }

  Future<void> _wipe() async {
    final store = ref.read(localStoreProvider);
    await store?.wipe();
    _wasOnline = true;
    state = const SyncState();
  }
}

/// The app-wide sync controller. Watch it from an always-alive logged-in widget
/// (`MainShell`) so its login/connectivity triggers actually fire.
final syncControllerProvider =
    NotifierProvider<SyncController, SyncState>(SyncController.new);
