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

  SyncState copyWith({bool? syncing, int? pending, Object? lastError}) =>
      SyncState(
        syncing: syncing ?? this.syncing,
        pending: pending ?? this.pending,
        lastError: lastError,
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
        unawaited(sync());
      } else if (event == AuthChangeEvent.signedOut) {
        unawaited(_wipe());
      }
    });

    // Best-effort initial sync (no-op if signed out; the engine guards on user).
    unawaited(sync());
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

  /// Flushes the outbox and refreshes the mirror, updating [state] as it goes.
  /// Serialised: a call while already syncing is ignored.
  Future<void> sync() async {
    final engine = ref.read(syncEngineProvider);
    if (engine == null || state.syncing) return;

    state = state.copyWith(syncing: true);
    try {
      final outcome = await engine.sync();
      state = SyncState(
        syncing: false,
        pending: outcome.pending,
        lastError: outcome.error,
      );
    } catch (e) {
      log.w('Sync falhou: $e');
      state = state.copyWith(syncing: false, lastError: e);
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
