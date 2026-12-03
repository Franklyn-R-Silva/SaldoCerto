// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/security/app_lock_provider.dart';

void main() {
  // SharedPreferences uses a platform channel; the mock needs the binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('seeds from appLockInitialProvider (correct from the first frame)', () {
    // Security requirement: the value must be right in build(), with no async
    // load that would leave the content briefly unlocked.
    final container = ProviderContainer(overrides: [
      appLockInitialProvider.overrideWithValue(true),
    ]);
    addTearDown(container.dispose);

    expect(container.read(appLockEnabledProvider), isTrue);
  });

  test('defaults to unlocked when there is no override', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(appLockEnabledProvider), isFalse);
  });

  test('setEnabled updates the state and persists to SharedPreferences', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(appLockEnabledProvider.notifier).setEnabled(true);

    expect(container.read(appLockEnabledProvider), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(appLockPrefKey), isTrue);
  });
}
