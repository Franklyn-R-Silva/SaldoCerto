// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

// Project imports:
import '../../l10n/app_localizations.dart';
import '../logging/app_logger.dart';
import 'app_lock_provider.dart';

/// Wraps the whole app (via `MaterialApp.router`'s `builder:`) and, when the
/// user has enabled the app lock, covers the UI with an opaque overlay that
/// demands biometric/device-credential auth on launch and on every return from
/// the background.
///
/// Being above the router means it also protects login/onboarding, and it lives
/// inside `MaterialApp` so `Theme`, `MediaQuery` and `Localizations` are all in
/// scope.
class LockGate extends ConsumerStatefulWidget {
  const LockGate({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  final _auth = LocalAuthentication();

  /// True while the overlay is shown and content must stay hidden.
  bool _locked = false;

  /// Guards against overlapping `authenticate()` calls (e.g. a resume event
  /// firing while a prompt is already up).
  bool _authenticating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // If the lock is on, start locked and prompt once the first frame is up.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (ref.read(appLockEnabledProvider)) {
        setState(() => _locked = true);
        unawaited(_authenticate());
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!ref.read(appLockEnabledProvider)) return;
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        // Re-lock once the app actually goes to the background, so its content
        // is hidden. We deliberately ignore `inactive` — it also fires for the
        // control center and for the biometric prompt itself.
        if (!_locked && mounted) setState(() => _locked = true);
      case AppLifecycleState.resumed:
        if (_locked) unawaited(_authenticate());
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  Future<void> _authenticate() async {
    if (_authenticating) return;
    _authenticating = true;
    final l10n = AppLocalizations.of(context);
    try {
      final ok = await _auth.authenticate(
        localizedReason: l10n.lockScreenPrompt,
        persistAcrossBackgrounding: true,
      );
      if (ok && mounted) setState(() => _locked = false);
    } on PlatformException catch (e, s) {
      log.w('Biometric authentication failed', error: e, stackTrace: s);
    } finally {
      _authenticating = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Watch so toggling the setting off at runtime immediately clears the lock.
    final enabled = ref.watch(appLockEnabledProvider);
    return Stack(
      children: [
        widget.child,
        if (enabled && _locked)
          _LockOverlay(onUnlock: () => unawaited(_authenticate())),
      ],
    );
  }
}

class _LockOverlay extends StatelessWidget {
  const _LockOverlay({required this.onUnlock});

  final VoidCallback onUnlock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Material(
      color: theme.colorScheme.surface,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_rounded,
              size: 64,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Text(
                l10n.lockScreenPrompt,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onUnlock,
              icon: const Icon(Icons.fingerprint_rounded),
              label: Text(l10n.lockScreenUnlock),
            ),
          ],
        ),
      ),
    );
  }
}
