// Package imports:
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The device's coarse network reachability, as a live boolean.
///
/// This reflects the OS network *interface* (Wi‑Fi/mobile up or not), which is
/// a cheap hint — the authoritative signal is whether a Supabase call actually
/// succeeds, so repositories still fall back to the local mirror on any network
/// error regardless of this value. Used mainly to drive the offline banner and
/// to kick a sync when connectivity returns.
final connectivityProvider = StreamProvider<bool>((ref) async* {
  final connectivity = Connectivity();
  bool isOnline(List<ConnectivityResult> results) =>
      results.any((r) => r != ConnectivityResult.none);

  yield isOnline(await connectivity.checkConnectivity());
  yield* connectivity.onConnectivityChanged.map(isOnline);
});

/// Current online state as a plain bool (defaults to online until the first
/// reading arrives, so the app never wrongly shows "offline" on cold start).
final isOnlineProvider = Provider<bool>((ref) {
  return ref.watch(connectivityProvider).asData?.value ?? true;
});
