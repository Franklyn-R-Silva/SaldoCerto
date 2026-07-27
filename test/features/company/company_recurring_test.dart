// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company_recurring_bill.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

CompanyTx _tx({required String desc, required double amount}) => CompanyTx(
      id: desc,
      companyId: 'c1',
      amount: amount,
      description: desc,
      occurredOn: DateTime(2026, 3, 10),
    );

CompanyRecurringBill _bill({
  required String name,
  required double amount,
  int dueDay = 5,
  bool active = true,
}) =>
    CompanyRecurringBill(
      id: name,
      companyId: 'c1',
      name: name,
      amount: amount,
      dueDay: dueDay,
      active: active,
    );

void main() {
  group('recurringDueDate', () {
    test('builds the due date within the selected month', () {
      final d = recurringDueDate(10, DateTime(2026, 3));
      expect(d, DateTime(2026, 3, 10));
    });

    test('clamps a day past the month length (31 → last day of February)', () {
      final d = recurringDueDate(31, DateTime(2026, 2));
      expect(d, DateTime(2026, 2, 28));
    });

    test('clamps a non-positive day up to the first', () {
      expect(recurringDueDate(0, DateTime(2026, 5)), DateTime(2026, 5, 1));
    });
  });

  group('billsToGenerate', () {
    test('returns active bills not already posted this month', () {
      final bills = [
        _bill(name: 'Aluguel', amount: 1200),
        _bill(name: 'Internet', amount: 100),
      ];
      final existing = [_tx(desc: 'Aluguel', amount: 1200)];
      final result = billsToGenerate(bills, existing);
      expect(result.map((b) => b.name), ['Internet']);
    });

    test('skips inactive bills', () {
      final bills = [_bill(name: 'Software', amount: 50, active: false)];
      expect(billsToGenerate(bills, const []), isEmpty);
    });

    test('dedups by name and amount (a different amount is not a dup)', () {
      final bills = [_bill(name: 'Energia', amount: 300)];
      final existing = [_tx(desc: 'Energia', amount: 250)];
      // Same name but different value → still needs generating.
      expect(billsToGenerate(bills, existing).map((b) => b.name), ['Energia']);
    });
  });
}
