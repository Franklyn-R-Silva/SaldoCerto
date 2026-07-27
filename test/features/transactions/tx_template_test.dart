// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/features/transactions/domain/models/tx_template.dart';

void main() {
  group('TxTemplate JSON', () {
    test('round-trips all fields', () {
      const t = TxTemplate(
        id: 'a1',
        label: 'Almoço',
        type: TxType.expense,
        amount: 32.5,
        description: 'Almoço no trabalho',
        categoryId: 'food',
        accountId: 'wallet',
        tags: ['trabalho', 'rotina'],
      );
      final back = TxTemplate.fromJson(t.toJson());
      expect(back.id, 'a1');
      expect(back.label, 'Almoço');
      expect(back.type, TxType.expense);
      expect(back.amount, 32.5);
      expect(back.description, 'Almoço no trabalho');
      expect(back.categoryId, 'food');
      expect(back.accountId, 'wallet');
      expect(back.tags, ['trabalho', 'rotina']);
    });

    test('tolerates missing optional fields', () {
      final t = TxTemplate.fromJson({
        'id': 'b2',
        'type': 'income',
        'amount': 100,
      });
      expect(t.label, '');
      expect(t.type, TxType.income);
      expect(t.description, '');
      expect(t.categoryId, isNull);
      expect(t.accountId, isNull);
      expect(t.tags, isEmpty);
    });
  });
}
