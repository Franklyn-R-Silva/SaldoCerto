// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company_cash_flow.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

import 'package:saldocerto/features/transactions/domain/models/transaction.dart'
    show TxType;

CompanyTx _pending({
  required String id,
  required double amount,
  TxType type = TxType.expense,
  DateTime? dueDate,
}) =>
    CompanyTx(
      id: id,
      companyId: 'c1',
      amount: amount,
      occurredOn: DateTime(2026, 3, 1),
      type: type,
      dueDate: dueDate,
      status: CompanyTxStatus.pending,
    );

void main() {
  final asOf = DateTime(2026, 3, 15);

  group('projectCashFlow bucketing', () {
    test('places each item in the right horizon relative to asOf', () {
      final proj = projectCashFlow([
        _pending(id: '1', amount: 100, dueDate: DateTime(2026, 3, 10)), // overdue
        _pending(id: '2', amount: 200, dueDate: DateTime(2026, 3, 18)), // next7
        _pending(id: '3', amount: 300, dueDate: DateTime(2026, 4, 5)), // next30
        _pending(id: '4', amount: 400, dueDate: DateTime(2026, 6, 1)), // later
        _pending(id: '5', amount: 500), // noDate
      ], asOf);

      expect(proj.overdue.outflow, 100);
      expect(proj.next7.outflow, 200);
      expect(proj.next30.outflow, 300);
      expect(proj.later.outflow, 400);
      expect(proj.noDate.outflow, 500);
    });

    test('boundaries: today → next7, +7d inclusive, +8d → next30', () {
      final proj = projectCashFlow([
        _pending(id: 'today', amount: 10, dueDate: DateTime(2026, 3, 15)),
        _pending(id: 'in7', amount: 20, dueDate: DateTime(2026, 3, 22)),
        _pending(id: 'in8', amount: 30, dueDate: DateTime(2026, 3, 23)),
      ], asOf);
      expect(proj.next7.outflow, 30); // today + in7
      expect(proj.next30.outflow, 30); // in8
    });

    test('net is inflow (income) minus outflow (expense) per bucket', () {
      final proj = projectCashFlow([
        _pending(
            id: 'in',
            amount: 500,
            type: TxType.income,
            dueDate: DateTime(2026, 3, 18)),
        _pending(id: 'out', amount: 200, dueDate: DateTime(2026, 3, 18)),
      ], asOf);
      expect(proj.next7.inflow, 500);
      expect(proj.next7.outflow, 200);
      expect(proj.next7.net, 300);
      expect(proj.netTotal, 300);
    });

    test('empty buckets report isEmpty', () {
      final proj = projectCashFlow([], asOf);
      expect(proj.overdue.isEmpty, isTrue);
      expect(proj.netTotal, 0);
    });
  });
}
