// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/accounts/domain/models/account.dart';

void main() {
  group('Account.iconData', () {
    test('falls back to the type icon when no key is set', () {
      const a = Account(
          id: '1', name: 'X', type: AccountType.creditCard, colorValue: 0);
      expect(a.iconData, AccountType.creditCard.icon);
    });

    test("treats the DB default 'wallet' as no explicit choice", () {
      const a = Account(
          id: '1',
          name: 'X',
          type: AccountType.savings,
          colorValue: 0,
          iconKey: 'wallet');
      expect(a.iconData, AccountType.savings.icon);
    });

    test('uses a known picked icon', () {
      const a = Account(
          id: '1',
          name: 'X',
          type: AccountType.checking,
          colorValue: 0,
          iconKey: 'card');
      expect(a.iconData, AccountIcons.all['card']);
    });
  });

  group('Account serialization', () {
    test('fromMap reads the icon key', () {
      final a = Account.fromMap({
        'id': '1',
        'name': 'X',
        'type': 'savings',
        'color': 10,
        'icon': 'card',
      });
      expect(a.iconKey, 'card');
      expect(a.type, AccountType.savings);
    });

    test('toInsert writes the wallet sentinel when no icon picked', () {
      const a =
          Account(id: '', name: 'X', type: AccountType.cash, colorValue: 5);
      final map = a.toInsert('u');
      expect(map['icon'], 'wallet');
      expect(map['user_id'], 'u');
    });

    test('toInsert writes the chosen icon', () {
      const a = Account(
          id: '',
          name: 'X',
          type: AccountType.cash,
          colorValue: 5,
          iconKey: 'bank');
      expect(a.toInsert('u')['icon'], 'bank');
    });
  });
}
