// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/recurring/domain/recurring_bill.dart';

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
    test('permanent bill is active every month', () {
      final b = _bill();
      expect(b.isPeriod, isFalse);
      expect(b.isActiveInMonth(DateTime(2026, 1, 1)), isTrue);
      expect(b.isActiveInMonth(DateTime(2030, 12, 1)), isTrue);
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
}
