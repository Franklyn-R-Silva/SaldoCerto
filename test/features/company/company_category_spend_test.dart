// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company_category.dart';
import 'package:saldocerto/features/company/domain/models/company_category_spend.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

import 'package:saldocerto/features/transactions/domain/models/transaction.dart'
    show TxType;

CompanyCategory _cat(String id, String name, {double? limit}) => CompanyCategory(
      id: id,
      companyId: 'c1',
      name: name,
      monthlyLimit: limit,
    );

CompanyTx _tx({
  required String id,
  String? categoryId,
  required double amount,
  TxType type = TxType.expense,
}) =>
    CompanyTx(
      id: id,
      companyId: 'c1',
      categoryId: categoryId,
      amount: amount,
      occurredOn: DateTime(2026, 3, 10),
      type: type,
    );

void main() {
  group('buildCategorySpend', () {
    test('sums settled expenses per category and sorts by spend desc', () {
      final cats = [_cat('a', 'Aluguel'), _cat('b', 'Marketing')];
      final txs = [
        _tx(id: '1', categoryId: 'a', amount: 100),
        _tx(id: '2', categoryId: 'b', amount: 300),
        _tx(id: '3', categoryId: 'b', amount: 50),
      ];
      final spends = buildCategorySpend(cats, txs);
      expect(spends.map((s) => s.category.id).toList(), ['b', 'a']);
      expect(spends[0].spent, 350);
      expect(spends[1].spent, 100);
    });

    test('ignores income and uncategorized entries', () {
      final cats = [_cat('a', 'Aluguel')];
      final txs = [
        _tx(id: '1', categoryId: 'a', amount: 100),
        _tx(id: '2', categoryId: 'a', amount: 999, type: TxType.income),
        _tx(id: '3', categoryId: null, amount: 500),
      ];
      final spends = buildCategorySpend(cats, txs);
      expect(spends.single.spent, 100);
    });

    test('returns categories with zero spend so their limit still shows', () {
      final spends = buildCategorySpend([_cat('a', 'Aluguel', limit: 200)], []);
      expect(spends.single.spent, 0);
      expect(spends.single.hasLimit, isTrue);
    });
  });

  group('CompanyCategorySpend getters', () {
    test('progress clamps to 1 and overBudget flips past the limit', () {
      final over =
          CompanyCategorySpend(category: _cat('a', 'x', limit: 200), spent: 250);
      expect(over.progress, 1.0);
      expect(over.overBudget, isTrue);

      final under =
          CompanyCategorySpend(category: _cat('a', 'x', limit: 200), spent: 50);
      expect(under.progress, closeTo(0.25, 1e-9));
      expect(under.overBudget, isFalse);
    });

    test('no limit → no progress, never over budget', () {
      final s = CompanyCategorySpend(category: _cat('a', 'x'), spent: 999);
      expect(s.hasLimit, isFalse);
      expect(s.progress, 0);
      expect(s.overBudget, isFalse);
    });
  });
}
