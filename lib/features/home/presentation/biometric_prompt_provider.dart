// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/session/account_scoped_flag.dart';

/// Tracks whether the one-time "enable app lock?" prompt — offered once to new
/// users right after onboarding — has already been shown.
///
/// `null` while loading, `false` when it should still be shown, `true` once
/// seen. Per-account (see [AccountScopedFlag]).
final biometricPromptSeenProvider =
    NotifierProvider<BiometricPromptController, bool?>(
        BiometricPromptController.new);

class BiometricPromptController extends AccountScopedFlag {
  @override
  String get baseKey => 'biometric_prompt_seen';
}
