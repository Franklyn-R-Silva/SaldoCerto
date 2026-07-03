// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../logging/app_logger.dart';

/// Whether the app requires biometric (or device-credential) authentication on
/// launch and whenever it returns from the background. Persisted in
/// SharedPreferences, in the same shape as [privacyProvider].
final appLockEnabledProvider =
    NotifierProvider<AppLockController, bool>(AppLockController.new);

class AppLockController extends Notifier<bool> {
  static const _key = 'app_lock_enabled';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_key) ?? false;
    if (enabled != state) state = enabled;
  }

  Future<void> setEnabled(bool value) async {
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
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
