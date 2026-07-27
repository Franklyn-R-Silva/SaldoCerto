// Flutter imports:
import 'package:flutter/material.dart' show DateTimeRange;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// Spent and income totals for one month.
class MonthTotal {
  const MonthTotal({required this.month, required this.spent, required this.income, this.variableSpent = 0});

  final DateTime month;

  /// Full monthly burn: variable expense transactions + active fixed bills.
  final double spent;
  final double income;

  /// The variable (transaction) part of [spent], excluding fixed bills. Lets
  /// consumers tell a month with real logged activity apart from one that only
  /// carries recurring bills (e.g. months before the user started using the
  /// app), which matters when averaging a representative monthly expense.
  final double variableSpent;
}

/// Totals for the last 6 months (oldest → newest), for the trend chart.
///
/// Each month's figures match the dashboard's full cashflow, not just the loose
/// transactions:
///   spent  = expense transactions + that month's active fixed bills
///   income = income transactions + active recurring income + salary
/// Salary is not a transaction, so without it the income line read ~0 for
/// salaried users; there is no salary history, so the *current* salary is used
/// as a proxy for every month (an approximation, but far better than zero).
///
/// Transactions are bucketed by **competence** (their invoice month for card
/// purchases), the same axis the dashboard uses — so the trend bar for a month
/// matches the "gasto do mês" the dashboard shows, instead of splitting a card
/// purchase into a different month by its purchase date.
final monthlyTotalsProvider = FutureProvider<List<MonthTotal>>((ref) async {
  // Recompute when the current month's transactions change (add/delete).
  ref.watch(transactionsControllerProvider);
  final repo = ref.watch(transactionRepositoryProvider);
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? const <RecurringBill>[];
  final salary = ref.watch(profileProvider).asData?.value.monthlySalary ?? 0;
  final now = DateTime.now();
  final start = DateTime(now.year, now.month - 5, 1);
  final end = DateTime(now.year, now.month + 1, 1);

  // Fetch one extra month back: a card purchase late in the month before `start`
  // can have its competence (invoice month) fall inside the window. The rows are
  // bucketed by competence below, so the extra month only supplies boundary rows.
  final txs = await repo.fetchBetween(DateTime(now.year, now.month - 6, 1), end);

  final spent = <String, double>{};
  final income = <String, double>{};
  String key(DateTime d) => '${d.year}-${d.month}';

  for (final t in txs) {
    if (t.isTransfer) continue; // transfers move money, not spend/earn it
    final k = key(t.competenceDate); // competence axis, matching the dashboard
    if (t.type == TxType.expense) {
      spent[k] = (spent[k] ?? 0) + t.amount;
    } else {
      income[k] = (income[k] ?? 0) + t.amount;
    }
  }

  return [
    for (var i = 0; i < 6; i++)
      () {
        final m = DateTime(start.year, start.month + i, 1);
        final k = key(m);
        final recurringExpense = bills
            .where((b) => b.isExpense && b.isActiveInMonth(m))
            .fold<double>(0, (s, b) => s + b.amount);
        final recurringIncome = bills
            .where((b) => b.isIncome && b.isActiveInMonth(m))
            .fold<double>(0, (s, b) => s + b.amount);
        return MonthTotal(
          month: m,
          spent: (spent[k] ?? 0) + recurringExpense,
          income: (income[k] ?? 0) + recurringIncome + salary,
          variableSpent: spent[k] ?? 0,
        );
      }(),
  ];
});

/// The custom report period chosen by the user (null = none, use the month).
final reportRangeProvider = NotifierProvider<ReportRange, DateTimeRange?>(ReportRange.new);

class ReportRange extends Notifier<DateTimeRange?> {
  @override
  DateTimeRange? build() {
    // Clear the selected range when the account changes, so the next user never
    // inherits (or exports) the previous account's report period.
    ref.watch(authUserIdProvider);
    return null;
  }

  void set(DateTimeRange? range) => state = range;
  void clear() => state = null;
}

/// Transactions + totals for the custom [reportRangeProvider], or null when no
/// range is selected. Reuses [TransactionRepository.fetchBetween].
class RangeReport {
  const RangeReport({required this.txs, required this.spent, required this.income});

  final List<Tx> txs;
  final double spent;
  final double income;
}

final rangeReportProvider = FutureProvider<RangeReport?>((ref) async {
  final range = ref.watch(reportRangeProvider);
  if (range == null) return null;
  final repo = ref.watch(transactionRepositoryProvider);
  // fetchBetween is [start, end); add a day so the end date is inclusive.
  final txs = await repo.fetchBetween(
    DateTime(range.start.year, range.start.month, range.start.day),
    DateTime(range.end.year, range.end.month, range.end.day).add(const Duration(days: 1)),
  );
  var spent = 0.0;
  var income = 0.0;
  for (final t in txs) {
    if (t.isTransfer) continue; // transfers move money, not spend/earn it
    if (t.type == TxType.expense) {
      spent += t.amount;
    } else {
      income += t.amount;
    }
  }
  return RangeReport(txs: txs, spent: spent, income: income);
});
