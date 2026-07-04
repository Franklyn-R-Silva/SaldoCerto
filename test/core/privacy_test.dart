// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/privacy/privacy_provider.dart';

const _prefKey = 'privacy_hide_balance';

/// Waits for the provider's async `_load` (SharedPreferences read) to settle.
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 30));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to visible (false) when nothing is stored', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);
    expect(c.read(privacyProvider), isFalse);
  });

  test('toggle hides balances and persists the choice', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);

    await c.read(privacyProvider.notifier).toggle();

    expect(c.read(privacyProvider), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(_prefKey), isTrue);
  });

  test('toggle twice returns to visible', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer();
    addTearDown(c.dispose);

    await c.read(privacyProvider.notifier).toggle();
    await c.read(privacyProvider.notifier).toggle();

    expect(c.read(privacyProvider), isFalse);
  });

  test('loads a persisted "hidden" value on build', () async {
    SharedPreferences.setMockInitialValues({_prefKey: true});
    final c = ProviderContainer();
    addTearDown(c.dispose);

    // build() returns false synchronously, then _load() applies the stored value.
    expect(c.read(privacyProvider), isFalse);
    await _settle();
    expect(c.read(privacyProvider), isTrue);
  });
}
