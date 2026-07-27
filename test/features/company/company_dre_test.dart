// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company_dre.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

import 'package:saldocerto/features/transactions/domain/models/transaction.dart'
    show TxType;

CompanyTx _tx({
  required double amount,
  required TxType type,
  String? categoryId,
}) =>
    CompanyTx(
      id: '$amount-$type-$categoryId',
      companyId: 'c1',
      amount: amount,
      categoryId: categoryId,
      type: type,
      occurredOn: DateTime(2026, 3, 1),
    );

void main() {
  group('buildDre', () {
    test('sums income into gross revenue and groups expenses by category', () {
      final settled = [
        _tx(amount: 5000, type: TxType.income),
        _tx(amount: 3000, type: TxType.income),
        _tx(amount: 1200, type: TxType.expense, categoryId: 'rent'),
        _tx(amount: 300, type: TxType.expense, categoryId: 'rent'),
        _tx(amount: 800, type: TxType.expense, categoryId: 'staff'),
      ];
      final dre = buildDre(settled, {'rent': 'Aluguel', 'staff': 'Pessoal'},
          uncategorizedLabel: 'Sem categoria');

      expect(dre.grossRevenue, 8000);
      expect(dre.totalExpenses, 2300);
      expect(dre.netResult, 5700);
      // Sorted by amount desc: rent (1500) before staff (800).
      expect(dre.expensesByCategory.first.label, 'Aluguel');
      expect(dre.expensesByCategory.first.amount, 1500);
      expect(dre.expensesByCategory[1].label, 'Pessoal');
    });

    test('expenses without a category fall under the uncategorized label', () {
      final dre = buildDre(
        [_tx(amount: 400, type: TxType.expense)],
        const {},
        uncategorizedLabel: 'Sem categoria',
      );
      expect(dre.expensesByCategory.single.label, 'Sem categoria');
      expect(dre.netResult, -400);
    });

    test('the result equals gross revenue minus total expenses', () {
      final dre = buildDre(
        [
          _tx(amount: 1000, type: TxType.income),
          _tx(amount: 250, type: TxType.expense, categoryId: 'x'),
        ],
        {'x': 'X'},
        uncategorizedLabel: 'Sem categoria',
      );
      expect(dre.netResult, dre.grossRevenue - dre.totalExpenses);
      expect(dre.netResult, 750);
    });
  });
}
