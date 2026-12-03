// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';

RecurringBill _bill({
  bool active = true,
  DateTime? startMonth,
  int? totalMonths,
}) {
  return RecurringBill(
    id: '1',
    categoryId: null,
    name: 'Conta',
    amount: 300,
    dueDay: 10,
    active: active,
    startMonth: startMonth,
    totalMonths: totalMonths,
  );
}

void main() {
  group('RecurringBill period logic', () {
    test('a permanent bill with no start month is active every month '
        '(pre-0042 row, before the backfill)', () {
      final b = _bill();
      expect(b.isPeriod, isFalse);
      expect(b.isActiveInMonth(DateTime(2026, 1, 1)), isTrue);
      expect(b.isActiveInMonth(DateTime(2030, 12, 1)), isTrue);
    });

    test('a permanent bill never counts before its start month', () {
      // Regression: a permanent bill applied to ALL of history, so a rent
      // registered in Jul/2026 was charged in Jan/2026, skewing the
      // 6-month chart, the emergency fund average and the rollover base.
      final b = _bill(startMonth: DateTime(2026, 7, 1));
      expect(b.isPeriod, isFalse);
      expect(b.isActiveInMonth(DateTime(2026, 1, 1)), isFalse); // did not exist yet
      expect(b.isActiveInMonth(DateTime(2026, 6, 1)), isFalse); // the month before
      expect(b.isActiveInMonth(DateTime(2026, 7, 1)), isTrue); // first month
      expect(b.isActiveInMonth(DateTime(2030, 12, 1)), isTrue); // no end
    });

    test('period bill is active only within its window', () {
      final b = _bill(startMonth: DateTime(2026, 7, 1), totalMonths: 12);
      expect(b.isActiveInMonth(DateTime(2026, 6, 1)), isFalse); // before
      expect(b.isActiveInMonth(DateTime(2026, 7, 1)), isTrue); // first
      expect(b.isActiveInMonth(DateTime(2027, 6, 1)), isTrue); // last
      expect(b.isActiveInMonth(DateTime(2027, 7, 1)), isFalse); // after
    });

    test('installment number tracks the parcel for the month', () {
      final b = _bill(startMonth: DateTime(2026, 7, 1), totalMonths: 12);
      expect(b.installmentNumberFor(DateTime(2026, 7, 1)), 1);
      expect(b.installmentNumberFor(DateTime(2026, 9, 1)), 3);
      expect(b.installmentNumberFor(DateTime(2027, 6, 1)), 12);
      expect(b.installmentNumberFor(DateTime(2027, 7, 1)), isNull);
    });

    test('paused bill is never active', () {
      final b = _bill(
          active: false, startMonth: DateTime(2026, 7, 1), totalMonths: 12);
      expect(b.isActiveInMonth(DateTime(2026, 7, 1)), isFalse);
    });

    test('endMonth is the inclusive last active month', () {
      final b = _bill(startMonth: DateTime(2026, 7, 1), totalMonths: 12);
      expect(b.endMonth, DateTime(2027, 6, 1));
    });
  });

  group('RecurringBill type', () {
    test('defaults to expense', () {
      final b = _bill();
      expect(b.isExpense, isTrue);
      expect(b.isIncome, isFalse);
    });

    test('fromMap reads the type and defaults to expense when absent', () {
      RecurringBill fromType(String? type) => RecurringBill.fromMap({
            'id': '1',
            'category_id': null,
            'name': 'Salário',
            'amount': 5000,
            'due_day': 5,
            'active': true,
            'type': ?type,
          });

      expect(fromType('income').isIncome, isTrue);
      expect(fromType('expense').isExpense, isTrue);
      expect(fromType(null).isExpense, isTrue);
    });

    test('toInsert/toUpdate carry the type column', () {
      const income = RecurringBill(
        id: '1',
        categoryId: null,
        name: 'Salário',
        amount: 5000,
        dueDay: 5,
        active: true,
        type: 'income',
      );
      expect(income.toInsert('u')['type'], 'income');
      expect(income.toUpdate()['type'], 'income');
    });

    test('copyWith can flip the type', () {
      final b = _bill();
      expect(b.copyWith(type: 'income').isIncome, isTrue);
      expect(b.isIncome, isFalse); // original unchanged
    });
  });
}
