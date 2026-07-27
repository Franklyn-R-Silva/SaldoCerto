// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/reports/application/annual_recap_provider.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

Tx _tx({
  required double amount,
  required DateTime on,
  TxType type = TxType.expense,
  String? categoryId,
  List<String> tags = const [],
  String? transferGroup,
}) =>
    Tx(
      id: 't',
      categoryId: categoryId,
      amount: amount,
      description: '',
      occurredOn: on,
      type: type,
      tags: tags,
      transferGroup: transferGroup,
    );

void main() {
  group('buildAnnualRecap', () {
    test('totals, per-month spend, savings rate and top-month', () {
      final r = buildAnnualRecap(2026, [
        _tx(amount: 1000, on: DateTime(2026, 1, 5), type: TxType.income),
        _tx(amount: 200, on: DateTime(2026, 1, 10), categoryId: 'food'),
        _tx(amount: 300, on: DateTime(2026, 3, 8), categoryId: 'food'),
        _tx(amount: 100, on: DateTime(2026, 3, 9), categoryId: 'fun'),
        _tx(amount: 999, on: DateTime(2025, 12, 31)), // other year → excluded
        _tx(amount: 50, on: DateTime(2026, 4, 1), transferGroup: 'g'), // transfer
      ]);

      expect(r.income, 1000);
      expect(r.expense, 600); // 200 + 300 + 100
      expect(r.monthlySpent[0], 200); // Jan
      expect(r.monthlySpent[2], 400); // Mar
      expect(r.topSpentMonth, 2); // March (index 2)
      expect(r.byCategoryId['food'], 500);
      expect(r.byCategoryId['fun'], 100);
      // savings rate = (1000 - 600) / 1000 = 0.4
      expect(r.savingsRate, closeTo(0.4, 1e-9));
    });

    test('empty year → isEmpty and zero savings rate', () {
      final r = buildAnnualRecap(2026, const []);
      expect(r.isEmpty, isTrue);
      expect(r.savingsRate, 0);
      expect(r.topSpentMonth, -1);
    });
  });
}
