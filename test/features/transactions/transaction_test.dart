// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

void main() {
  group('Tx.fromMap', () {
    test('reads installment metadata and labels the parcel', () {
      final tx = Tx.fromMap({
        'id': 'a',
        'category_id': 'c',
        'amount': 10.5,
        'description': 'Notebook',
        'occurred_on': '2026-03-15',
        'type': 'expense',
        'account_id': 'acc',
        'installment_group': 'g',
        'installment_number': 2,
        'installment_total': 3,
      });
      expect(tx.isInstallment, isTrue);
      expect(tx.installmentLabel, '2/3');
      expect(tx.isTransfer, isFalse);
    });

    test('flags a transfer leg when transfer_group is set', () {
      final tx = Tx.fromMap({
        'id': 'a',
        'category_id': null,
        'amount': 5,
        'description': '',
        'occurred_on': '2026-03-15',
        'type': 'income',
        'transfer_group': 'tg',
      });
      expect(tx.isTransfer, isTrue);
      expect(tx.isInstallment, isFalse);
    });

    test('reads tags array and defaults to empty when absent', () {
      final withTags = Tx.fromMap({
        'id': 'a',
        'category_id': 'c',
        'amount': 1,
        'description': 'd',
        'occurred_on': '2026-03-15',
        'type': 'expense',
        'tags': ['viagem', 'reembolsável'],
      });
      expect(withTags.tags, ['viagem', 'reembolsável']);

      final noTags = Tx.fromMap({
        'id': 'b',
        'category_id': 'c',
        'amount': 1,
        'description': 'd',
        'occurred_on': '2026-03-15',
        'type': 'expense',
      });
      expect(noTags.tags, isEmpty);
    });
  });

  group('Tx.insertMap', () {
    test('omits optional columns for a plain expense', () {
      final map = Tx.insertMap(
        userId: 'u',
        categoryId: null,
        amount: 1,
        description: 'd',
        occurredOn: DateTime(2026, 3, 15),
        type: TxType.expense,
      );
      expect(map.containsKey('account_id'), isFalse);
      expect(map.containsKey('installment_group'), isFalse);
      expect(map.containsKey('transfer_group'), isFalse);
      expect(map['occurred_on'], '2026-03-15');
    });

    test('includes optional columns when provided', () {
      final map = Tx.insertMap(
        userId: 'u',
        categoryId: 'c',
        amount: 1,
        description: 'd',
        occurredOn: DateTime(2026, 3, 15),
        type: TxType.expense,
        accountId: 'acc',
        installmentGroup: 'g',
        installmentNumber: 1,
        installmentTotal: 2,
        transferGroup: 'tg',
      );
      expect(map['account_id'], 'acc');
      expect(map['installment_total'], 2);
      expect(map['transfer_group'], 'tg');
    });

    test('omits tags when empty but includes them when present', () {
      final without = Tx.insertMap(
        userId: 'u',
        categoryId: 'c',
        amount: 1,
        description: 'd',
        occurredOn: DateTime(2026, 3, 15),
        type: TxType.expense,
      );
      expect(without.containsKey('tags'), isFalse);

      final withTags = Tx.insertMap(
        userId: 'u',
        categoryId: 'c',
        amount: 1,
        description: 'd',
        occurredOn: DateTime(2026, 3, 15),
        type: TxType.expense,
        tags: const ['viagem'],
      );
      expect(withTags['tags'], const ['viagem']);
    });
  });
}
