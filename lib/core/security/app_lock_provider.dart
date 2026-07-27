// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/logging/app_logger.dart';

/// SharedPreferences key for the app-lock flag (shared with `main.dart`, which
/// preloads it).
const appLockPrefKey = 'app_lock_enabled';

/// The persisted app-lock flag, preloaded in `main()` and injected via override
/// so the lock gate has the correct value on the very first frame. Defaults to
/// `false` where not overridden (web/tests).
final appLockInitialProvider = Provider<bool>((_) => false);

/// Whether the app requires biometric (or device-credential) authentication on
/// launch and whenever it returns from the background. Seeded from
/// [appLockInitialProvider] (so it's correct at first frame — a security-
/// sensitive requirement: an async load would leave content briefly unlocked).
final appLockEnabledProvider = NotifierProvider<AppLockController, bool>(AppLockController.new);

class AppLockController extends Notifier<bool> {
  @override
  bool build() => ref.read(appLockInitialProvider);

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(appLockPrefKey, value);
  }
}

/// Whether the current device can actually perform biometric or device
/// credential authentication. Used to disable the lock toggle when there is no
/// hardware/enrollment to back it.
final biometricAvailableProvider = FutureProvider<bool>((ref) async {
  final auth = LocalAuthentication();
  try {
    final supported = await auth.isDeviceSupported();
    final canCheck = await auth.canCheckBiometrics;
    return supported && canCheck;
  } on Exception catch (e, s) {
    log.w('Biometric availability check failed', error: e, stackTrace: s);
    return false;
  }
});
