// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/security/app_lock_provider.dart';

void main() {
  group('appLockEnabledProvider', () {
    test('seeds from the preloaded initial value (locks on first frame)', () {
      final c = ProviderContainer(overrides: [
        appLockInitialProvider.overrideWithValue(true),
      ]);
      addTearDown(c.dispose);
      // Read synchronously — no async load — so the lock gate sees `true`
      // immediately on cold start instead of a transient `false`.
      expect(c.read(appLockEnabledProvider), isTrue);
    });

    test('defaults to false when not overridden', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(appLockEnabledProvider), isFalse);
    });
  });
}
