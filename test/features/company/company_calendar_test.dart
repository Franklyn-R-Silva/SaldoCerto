// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company_calendar.dart';
import 'package:saldocerto/features/company/domain/models/company_recurring_bill.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

import 'package:saldocerto/features/transactions/domain/models/transaction.dart'
    show TxType;

CompanyTx _tx({
  required String id,
  required double amount,
  TxType type = TxType.expense,
  required DateTime occurredOn,
  DateTime? dueDate,
  CompanyTxStatus status = CompanyTxStatus.settled,
}) =>
    CompanyTx(
      id: id,
      companyId: 'c1',
      amount: amount,
      occurredOn: occurredOn,
      type: type,
      dueDate: dueDate,
      status: status,
    );

CompanyRecurringBill _bill({
  required String id,
  required int dueDay,
  bool active = true,
}) =>
    CompanyRecurringBill(
      id: id,
      companyId: 'c1',
      name: 'Aluguel',
      amount: 100,
      dueDay: dueDay,
      active: active,
    );

void main() {
  final month = DateTime(2026, 3, 1);

  group('buildCompanyCalendar', () {
    test('settled entries mark income/expense on their occurredOn day', () {
      final markers = buildCompanyCalendar([
        _tx(id: '1', amount: 100, type: TxType.income, occurredOn: DateTime(2026, 3, 5)),
        _tx(id: '2', amount: 50, occurredOn: DateTime(2026, 3, 5)),
        _tx(id: '3', amount: 20, occurredOn: DateTime(2026, 3, 12)),
      ], const [], month);

      expect(markers[5]!.hasIncome, isTrue);
      expect(markers[5]!.hasExpense, isTrue);
      expect(markers[5]!.hasDue, isFalse);
      expect(markers[12]!.hasExpense, isTrue);
      expect(markers.containsKey(6), isFalse);
    });

    test('pending entries mark a due dot on their dueDate day', () {
      final markers = buildCompanyCalendar([
        _tx(
            id: 'p',
            amount: 100,
            occurredOn: DateTime(2026, 3, 1),
            dueDate: DateTime(2026, 3, 20),
            status: CompanyTxStatus.pending),
      ], const [], month);

      expect(markers[20]!.hasDue, isTrue);
      expect(markers[20]!.hasExpense, isFalse); // pending is not a settled dot
    });

    test('active recurring bills mark a due dot, clamped to month length', () {
      // February has 28 days in 2026; a bill due on the 31st lands on the 28th.
      final feb = DateTime(2026, 2, 1);
      final markers = buildCompanyCalendar(const [], [
        _bill(id: 'r1', dueDay: 10),
        _bill(id: 'r2', dueDay: 31),
        _bill(id: 'inactive', dueDay: 15, active: false),
      ], feb);

      expect(markers[10]!.hasDue, isTrue);
      expect(markers[28]!.hasDue, isTrue);
      expect(markers.containsKey(15), isFalse); // inactive is skipped
    });

    test('ignores entries outside the given month', () {
      final markers = buildCompanyCalendar([
        _tx(id: 'other', amount: 100, occurredOn: DateTime(2026, 4, 5)),
      ], const [], month);
      expect(markers.isEmpty, isTrue);
    });
  });
}
