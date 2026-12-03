// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/application/company_providers.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart'
    show TxType;

CompanyTx _pending({
  required double amount,
  required TxType type,
  DateTime? dueDate,
}) {
  return CompanyTx(
    id: 'id-$amount-${type.name}-${dueDate?.toIso8601String()}',
    companyId: 'c1',
    amount: amount,
    occurredOn: DateTime(2026, 7, 1),
    type: type,
    dueDate: dueDate,
    status: CompanyTxStatus.pending,
  );
}

void main() {
  group('computeCompanyAging', () {
    final asOf = DateTime(2026, 7, 26);

    test('sums payables and receivables separately', () {
      final aging = computeCompanyAging([
        _pending(amount: 100, type: TxType.expense),
        _pending(amount: 250, type: TxType.expense),
        _pending(amount: 400, type: TxType.income),
      ], asOf);
      expect(aging.payable, 350);
      expect(aging.receivable, 400);
      expect(aging.overduePayable, 0);
      expect(aging.overdueReceivable, 0);
    });

    test('counts only items whose due date is strictly before today', () {
      final aging = computeCompanyAging([
        _pending(
            amount: 100, type: TxType.expense, dueDate: DateTime(2026, 7, 20)),
        _pending(
            amount: 200, type: TxType.income, dueDate: DateTime(2026, 7, 10)),
        _pending(
            amount: 500, type: TxType.expense, dueDate: DateTime(2026, 8, 1)),
      ], asOf);
      expect(aging.payable, 600);
      expect(aging.receivable, 200);
      // Overdue split by direction: the 100 bill the company did not pay
      // and the 200 invoice the customer did not pay are opposite problems.
      expect(aging.overduePayable, 100);
      expect(aging.overdueReceivable, 200);
    });

    test('an overdue receivable is never reported as company debt', () {
      // Regression: an overdue receivable invoice was added to `overdue` and the screen
      // showed "Vencidas: R$ 1.000" in amber for a company that owed
      // nothing; the delay was the customer's.
      final aging = computeCompanyAging([
        _pending(
            amount: 1000, type: TxType.income, dueDate: DateTime(2026, 7, 1)),
      ], asOf);
      expect(aging.overduePayable, 0);
      expect(aging.overdueReceivable, 1000);
    });

    test('a due date equal to today is not overdue yet', () {
      final aging = computeCompanyAging([
        _pending(
            amount: 100, type: TxType.expense, dueDate: DateTime(2026, 7, 26)),
      ], asOf);
      expect(aging.overduePayable, 0);
    });

    test('an item due earlier today (with a time) is still not overdue', () {
      // `asOf` carries a time-of-day; aging must compare on the date only.
      final aging = computeCompanyAging([
        _pending(
            amount: 100, type: TxType.expense, dueDate: DateTime(2026, 7, 26)),
      ], DateTime(2026, 7, 26, 15, 30));
      expect(aging.overduePayable, 0);
    });

    test('items without a due date never count as overdue', () {
      final aging = computeCompanyAging([
        _pending(amount: 100, type: TxType.expense),
      ], asOf);
      expect(aging.overduePayable, 0);
      expect(aging.overdueReceivable, 0);
    });

    test('empty list yields zeros', () {
      final aging = computeCompanyAging(const [], asOf);
      expect(aging.payable, 0);
      expect(aging.receivable, 0);
      expect(aging.overduePayable, 0);
      expect(aging.overdueReceivable, 0);
    });
  });
}
