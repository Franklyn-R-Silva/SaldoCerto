// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/reports/application/category_trend_providers.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

class _MockTxRepo extends Mock implements TransactionRepository {}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Tx _tx({
  required double amount,
  String type = 'expense',
  String? categoryId,
  String? transferGroup,
  DateTime? on,
  DateTime? competence,
}) {
  final d = on ?? DateTime(2026, 7, 15);
  return Tx.fromMap({
    'id': 't$amount$type${categoryId ?? ''}${transferGroup ?? ''}',
    'amount': amount,
    'type': type,
    'category_id': categoryId,
    'transfer_group': transferGroup,
    'occurred_on': _iso(d),
    if (competence != null) 'competence_date': _iso(competence),
  });
}

void main() {
  setUpAll(() {
    registerFallbackValue(DateTime(2020));
    registerFallbackValue(MonthRange(DateTime(2020)));
  });

  test(
      'categoryTrend: 6 buckets; only that category expenses, excluding income and transfers',
      () async {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 15);
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    when(() => repo.fetchBetween(any(), any())).thenAnswer((_) async => [
          _tx(amount: 100, categoryId: 'food', on: thisMonth),
          _tx(amount: 40, categoryId: 'other', on: thisMonth), // wrong category
          _tx(amount: 20, type: 'income', categoryId: 'food', on: thisMonth),
          _tx(
              amount: 500,
              transferGroup: 'g',
              categoryId: 'food',
              on: thisMonth), // transfer
        ]);

    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWithValue('u'),
    ]);
    addTearDown(c.dispose);

    await c.read(transactionsControllerProvider.future);
    final totals = await c.read(categoryTrendProvider('food').future);

    expect(totals.length, 6);
    expect(totals.last.month.month, now.month);
    expect(totals.last.spent, 100); // only the food expense counts
    expect(totals.first.spent, 0); // earlier months empty
  });

  test('categoryTrend buckets by competence, not purchase date', () async {
    final now = DateTime.now();
    final thisMonthFirst = DateTime(now.year, now.month, 1);
    final prevMonthLast = thisMonthFirst.subtract(const Duration(days: 1));
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    // A card purchase made LAST month whose invoice closes THIS month.
    when(() => repo.fetchBetween(any(), any())).thenAnswer((_) async => [
          _tx(
              amount: 100,
              categoryId: 'food',
              on: prevMonthLast,
              competence: thisMonthFirst),
        ]);

    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWithValue('u'),
    ]);
    addTearDown(c.dispose);

    await c.read(transactionsControllerProvider.future);
    final totals = await c.read(categoryTrendProvider('food').future);

    expect(totals.last.spent, 100); // current bucket, by competence
    expect(totals[totals.length - 2].spent, 0); // not last month's bucket
  });
}
