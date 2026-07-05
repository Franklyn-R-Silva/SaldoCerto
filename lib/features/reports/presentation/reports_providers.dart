// Flutter imports:
import 'package:flutter/material.dart' show DateTimeRange;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/supabase/supabase_providers.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';

/// Spent and income totals for one month.
class MonthTotal {
  const MonthTotal({
    required this.month,
    required this.spent,
    required this.income,
  });

  final DateTime month;
  final double spent;
  final double income;
}

/// Totals for the last 6 months (oldest → newest), for the trend chart.
final monthlyTotalsProvider = FutureProvider<List<MonthTotal>>((ref) async {
  // Recompute when the current month's transactions change (add/delete).
  ref.watch(transactionsControllerProvider);
  final repo = ref.watch(transactionRepositoryProvider);
  final now = DateTime.now();
  final start = DateTime(now.year, now.month - 5, 1);
  final end = DateTime(now.year, now.month + 1, 1);

  final txs = await repo.fetchBetween(start, end);

  final spent = <String, double>{};
  final income = <String, double>{};
  String key(DateTime d) => '${d.year}-${d.month}';

  for (final t in txs) {
    if (t.isTransfer) continue; // transfers move money, not spend/earn it
    final k = key(t.occurredOn);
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
        return MonthTotal(
          month: m,
          spent: spent[k] ?? 0,
          income: income[k] ?? 0,
        );
      }(),
  ];
});

/// The custom report period chosen by the user (null = none, use the month).
final reportRangeProvider =
    NotifierProvider<ReportRange, DateTimeRange?>(ReportRange.new);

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
  const RangeReport({
    required this.range,
    required this.txs,
    required this.spent,
    required this.income,
  });

  final DateTimeRange range;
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
    DateTime(range.end.year, range.end.month, range.end.day)
        .add(const Duration(days: 1)),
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
  return RangeReport(range: range, txs: txs, spent: spent, income: income);
});
