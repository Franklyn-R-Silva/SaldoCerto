// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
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
