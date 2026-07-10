// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';

// Trava o contrato de isolamento multi-conta: chaves de SharedPreferences
// precisam ser distintas por usuário, e "deslogado" precisa significar "não
// carrega/persiste nada". Ver CLAUDE.md § "Account isolation".
void main() {
  group('userScopedKey', () {
    test('retorna null quando deslogado (uid null)', () {
      expect(userScopedKey('tx_templates', null), isNull);
    });

    test('embute o uid na chave quando logado', () {
      final key = userScopedKey('tx_templates', 'user-a');
      expect(key, isNotNull);
      expect(key, contains('user-a'));
      expect(key, startsWith('tx_templates'));
    });

    test('contas diferentes geram chaves diferentes (sem vazamento)', () {
      final a = userScopedKey('tx_templates', 'user-a');
      final b = userScopedKey('tx_templates', 'user-b');
      expect(a, isNot(equals(b)));
    });

    test('bases diferentes para o mesmo usuário não colidem', () {
      final templates = userScopedKey('tx_templates', 'user-a');
      final reserve = userScopedKey('emergency_reserve', 'user-a');
      expect(templates, isNot(equals(reserve)));
    });

    test('é determinística (mesma entrada, mesma chave)', () {
      expect(
        userScopedKey('quick_entry', 'user-a'),
        equals(userScopedKey('quick_entry', 'user-a')),
      );
    });
  });
}
