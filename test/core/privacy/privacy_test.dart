// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/privacy/privacy_provider.dart';
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

// The real key is scoped per account (privacy_hide_balance__<uid>).
String _keyFor(String uid) => userScopedKey('privacy_hide_balance', uid)!;

/// Waits for the async `_load` (SharedPreferences read) to settle.
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 30));

ProviderContainer _containerFor(String? uid) {
  final c = ProviderContainer(
    overrides: [authUserIdProvider.overrideWithValue(uid)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('defaults to visible (false) when nothing is saved', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor('user-a');
    expect(c.read(privacyProvider), isFalse);
  });

  test('toggle hides balances and persists to the scoped key', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor('user-a');

    await c.read(privacyProvider.notifier).toggle();

    expect(c.read(privacyProvider), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(_keyFor('user-a')), isTrue);
  });

  test('toggling twice goes back to visible', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor('user-a');

    await c.read(privacyProvider.notifier).toggle();
    await c.read(privacyProvider.notifier).toggle();

    expect(c.read(privacyProvider), isFalse);
  });

  test('loads the persisted "hidden" value on build', () async {
    SharedPreferences.setMockInitialValues({_keyFor('user-a'): true});
    final c = _containerFor('user-a');

    // build() returns false synchronously; _load() applies the saved value.
    expect(c.read(privacyProvider), isFalse);
    await _settle();
    expect(c.read(privacyProvider), isTrue);
  });

  test('isolation: account A choice does not leak to account B', () async {
    // A hid the balance; B never touched it.
    SharedPreferences.setMockInitialValues({_keyFor('user-a'): true});

    final b = _containerFor('user-b');
    expect(b.read(privacyProvider), isFalse);
    await _settle();
    expect(b.read(privacyProvider), isFalse); // B stays visible; it did not inherit A

    final a = _containerFor('user-a');
    expect(a.read(privacyProvider), isFalse); // triggers build/_load (lazy)
    await _settle();
    expect(a.read(privacyProvider), isTrue); // A keeps its own choice
  });

  test('signed out (uid null) stays visible and does not persist', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor(null);

    await c.read(privacyProvider.notifier).toggle();
    expect(c.read(privacyProvider), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(_keyFor('user-a')), isNull);
  });
}
