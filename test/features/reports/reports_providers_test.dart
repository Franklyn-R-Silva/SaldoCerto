// Flutter imports:
import 'package:flutter/material.dart' show DateTimeRange;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/profile/domain/models/profile.dart';
import 'package:saldocerto/features/reports/application/reports_providers.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

class _MockTxRepo extends Mock implements TransactionRepository {}

String _iso(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Tx _tx({
  required double amount,
  String type = 'expense',
  String? transferGroup,
  DateTime? on,
  DateTime? competence,
}) {
  final d = on ?? DateTime(2026, 7, 15);
  return Tx.fromMap({
    'id': 't$amount$type${transferGroup ?? ''}',
    'amount': amount,
    'type': type,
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

  test('monthlyTotals: 6 buckets; current month totals exclude transfers',
      () async {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 15);
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    when(() => repo.fetchBetween(any(), any())).thenAnswer((_) async => [
          _tx(amount: 100, on: thisMonth),
          _tx(amount: 50, type: 'income', on: thisMonth),
          _tx(amount: 500, transferGroup: 'g', on: thisMonth), // excluded
        ]);

    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWithValue('test-user'),
    ]);
    addTearDown(c.dispose);

    // Settle the watched controller first so monthlyTotals computes once (its
    // ref.watch would otherwise re-fire when the controller resolves).
    await c.read(transactionsControllerProvider.future);
    final totals = await c.read(monthlyTotalsProvider.future);
    expect(totals.length, 6);
    final last = totals.last; // newest bucket = current month
    expect(last.month.month, now.month);
    expect(last.spent, 100);
    expect(last.income, 50);
  });

  test('monthlyTotals: income includes the salary baseline every month',
      () async {
    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month, 15);
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    when(() => repo.fetchBetween(any(), any())).thenAnswer((_) async => [
          _tx(amount: 100, on: thisMonth),
          _tx(amount: 50, type: 'income', on: thisMonth),
        ]);

    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      profileProvider
          .overrideWith((ref) async => const Profile(id: 'u', monthlySalary: 2000)),
      authUserIdProvider.overrideWithValue('test-user'),
    ]);
    addTearDown(c.dispose);

    await c.read(transactionsControllerProvider.future);
    await c.read(profileProvider.future);
    final totals = await c.read(monthlyTotalsProvider.future);

    final last = totals.last; // current month
    // income = income tx (50) + salary (2000); spent = expense tx (100).
    expect(last.income, 2050);
    expect(last.spent, 100);
    // Earlier months (no transactions) still carry the salary baseline.
    expect(totals.first.income, 2000);
  });

  test('monthlyTotals buckets by competence, not purchase date', () async {
    final now = DateTime.now();
    final thisMonthFirst = DateTime(now.year, now.month, 1);
    final prevMonthLast = thisMonthFirst.subtract(const Duration(days: 1));
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    // A card purchase made LAST month whose invoice closes THIS month →
    // competence = this month. It must land in the current bucket, not last's.
    when(() => repo.fetchBetween(any(), any())).thenAnswer((_) async => [
          _tx(amount: 100, on: prevMonthLast, competence: thisMonthFirst),
        ]);

    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWithValue('test-user'),
    ]);
    addTearDown(c.dispose);

    await c.read(transactionsControllerProvider.future);
    final totals = await c.read(monthlyTotalsProvider.future);
    expect(totals.last.month.month, now.month);
    expect(totals.last.spent, 100); // counted this month by competence
    expect(totals[totals.length - 2].spent, 0); // not in last month's bucket
  });

  test('rangeReport: null when no range selected', () async {
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWithValue('test-user'),
    ]);
    addTearDown(c.dispose);
    expect(await c.read(rangeReportProvider.future), isNull);
  });

  test('rangeReport: excludes transfers and makes the end date inclusive',
      () async {
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    when(() => repo.fetchBetween(any(), any())).thenAnswer((_) async => [
          _tx(amount: 100),
          _tx(amount: 30, type: 'income'),
          _tx(amount: 500, transferGroup: 'g'),
        ]);

    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWithValue('test-user'),
    ]);
    addTearDown(c.dispose);

    c.read(reportRangeProvider.notifier).set(
          DateTimeRange(
              start: DateTime(2026, 7, 1), end: DateTime(2026, 7, 31)),
        );
    final report = await c.read(rangeReportProvider.future);
    expect(report, isNotNull);
    expect(report!.spent, 100);
    expect(report.income, 30);

    // fetchBetween is [start, end); the provider adds a day so the 31st counts.
    final captured =
        verify(() => repo.fetchBetween(captureAny(), captureAny())).captured;
    expect(captured[1], DateTime(2026, 8, 1));
  });
}
