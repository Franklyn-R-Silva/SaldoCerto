// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';

void main() {
  group('RecurringBill.fromMap', () {
    test('parses start_month ISO and defaults due_day/active', () {
      final b = RecurringBill.fromMap({
        'id': 'b1',
        'category_id': null,
        'name': 'Rent',
        'amount': 1500,
        'start_month': '2026-07-01',
        'total_months': 12,
      });
      expect(b.startMonth, DateTime(2026, 7, 1));
      expect(b.totalMonths, 12);
      expect(b.dueDay, 1); // default
      expect(b.active, isTrue); // default
      expect(b.isExpense, isTrue);
    });
  });

  group('endMonth (inclusive last active month)', () {
    test('wraps across December', () {
      final b = RecurringBill(
        id: 'b1',
        categoryId: null,
        name: 'Loan',
        amount: 100,
        dueDay: 5,
        active: true,
        startMonth: DateTime(2026, 8, 1),
        totalMonths: 6,
      );
      // Aug 2026 + 6 months inclusive -> Jan 2027.
      expect(b.endMonth, DateTime(2027, 1, 1));
    });

    test('is null for a permanent bill', () {
      const b = RecurringBill(
          id: 'b1',
          categoryId: null,
          name: 'Netflix',
          amount: 40,
          dueDay: 10,
          active: true);
      expect(b.endMonth, isNull);
      expect(b.isPeriod, isFalse);
    });
  });

  group('toInsert', () {
    test('writes start_month as yyyy-MM-01', () {
      final b = RecurringBill(
        id: 'b1',
        categoryId: null,
        name: 'Loan',
        amount: 100,
        dueDay: 5,
        active: true,
        startMonth: DateTime(2026, 3, 15), // any day → normalized to the 1st
        totalMonths: 3,
      );
      expect(b.toInsert('u1')['start_month'], '2026-03-01');
    });
  });

  test('copyWith(clearPeriod) drops the end but keeps the start month', () {
    final b = RecurringBill(
      id: 'b1',
      categoryId: null,
      name: 'Loan',
      amount: 100,
      dueDay: 5,
      active: true,
      startMonth: DateTime(2026, 1, 1),
      totalMonths: 12,
    );
    final permanent = b.copyWith(clearPeriod: true);
    // It becomes permanent: it stops expiring, but it is still active since Jan/2026;
    // clearing the start would make it count in months before it was created.
    expect(permanent.startMonth, DateTime(2026, 1, 1));
    expect(permanent.totalMonths, isNull);
    expect(permanent.isPeriod, isFalse);
    expect(permanent.isActiveInMonth(DateTime(2025, 12, 1)), isFalse);
    expect(permanent.isActiveInMonth(DateTime(2027, 6, 1)), isTrue);
  });
}
