// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';

/// Income/expense on an account within the selected month.
class AccountMonth {
  const AccountMonth({required this.income, required this.expense});
  final double income;
  final double expense;

  double get net => income - expense;
}

/// Per-account movement for the selected month (keyed by account id).
final accountMonthProvider = Provider<Map<String, AccountMonth>>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? [];
  final income = <String, double>{};
  final expense = <String, double>{};
  for (final t in txs) {
    final id = t.accountId;
    if (id == null) continue;
    if (t.type == TxType.expense) {
      expense[id] = (expense[id] ?? 0) + t.amount;
    } else {
      income[id] = (income[id] ?? 0) + t.amount;
    }
  }
  final ids = {...income.keys, ...expense.keys};
  return {
    for (final id in ids)
      id: AccountMonth(income: income[id] ?? 0, expense: expense[id] ?? 0),
  };
});
