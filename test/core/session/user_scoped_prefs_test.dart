// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';

// Locks in the multi-account isolation contract: SharedPreferences keys
// must be distinct per user, and "signed out" must mean "load/persist
// nothing". See CLAUDE.md § "Account isolation".
void main() {
  group('userScopedKey', () {
    test('returns null when signed out (uid null)', () {
      expect(userScopedKey('tx_templates', null), isNull);
    });

    test('embeds the uid in the key when signed in', () {
      final key = userScopedKey('tx_templates', 'user-a');
      expect(key, isNotNull);
      expect(key, contains('user-a'));
      expect(key, startsWith('tx_templates'));
    });

    test('different accounts produce different keys (no leak)', () {
      final a = userScopedKey('tx_templates', 'user-a');
      final b = userScopedKey('tx_templates', 'user-b');
      expect(a, isNot(equals(b)));
    });

    test('different bases for the same user do not collide', () {
      final templates = userScopedKey('tx_templates', 'user-a');
      final reserve = userScopedKey('emergency_reserve', 'user-a');
      expect(templates, isNot(equals(reserve)));
    });

    test('is deterministic (same input, same key)', () {
      expect(
        userScopedKey('quick_entry', 'user-a'),
        equals(userScopedKey('quick_entry', 'user-a')),
      );
    });
  });
}
