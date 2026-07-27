// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';
import 'package:saldocerto/features/reports/application/reports_providers.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// The last-6-months spending trend for a SINGLE category (oldest → newest).
///
/// Mirrors [monthlyTotalsProvider] (same competence axis, same "one extra month
/// back" so a card purchase's invoice month lands correctly, same inclusion of
/// active fixed bills) but scopes every figure to one `categoryId`, so the
/// category-trend chart reads exactly like that category's slice of the
/// dashboard. Only expenses matter here, so [MonthTotal.income] is always 0.
final categoryTrendProvider = FutureProvider.family<List<MonthTotal>, String>((ref, categoryId) async {
  // Recompute when the current month's transactions change (add/delete).
  ref.watch(transactionsControllerProvider);
  final repo = ref.watch(transactionRepositoryProvider);
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? const <RecurringBill>[];
  final now = DateTime.now();
  final start = DateTime(now.year, now.month - 5, 1);
  final end = DateTime(now.year, now.month + 1, 1);

  final txs = await repo.fetchBetween(DateTime(now.year, now.month - 6, 1), end);

  final spent = <String, double>{};
  String key(DateTime d) => '${d.year}-${d.month}';

  for (final t in txs) {
    if (t.isTransfer || t.type != TxType.expense) continue;
    if (t.categoryId != categoryId) continue;
    spent[key(t.competenceDate)] = (spent[key(t.competenceDate)] ?? 0) + t.amount;
  }

  return [
    for (var i = 0; i < 6; i++)
      () {
        final m = DateTime(start.year, start.month + i, 1);
        final recurring = bills
            .where((b) => b.isExpense && b.categoryId == categoryId && b.isActiveInMonth(m))
            .fold<double>(0, (s, b) => s + b.amount);
        return MonthTotal(month: m, spent: (spent[key(m)] ?? 0) + recurring, income: 0);
      }(),
  ];
});
