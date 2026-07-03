// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../data/accounts_repository.dart';
import 'accounts_controller.dart';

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

/// All-time balance per account (keyed by account id): opening balance plus
/// every income and expense. Refreshes when accounts or transactions change.
final accountBalancesProvider = FutureProvider<Map<String, double>>((ref) async {
  // Re-run when accounts (opening balance) or transactions change.
  ref.watch(accountsControllerProvider);
  ref.watch(transactionsControllerProvider);
  final repo = ref.watch(accountsRepositoryProvider);
  return repo.fetchBalances();
});

DateTime _clampedDay(int year, int month, int day) {
  final lastDay = DateTime(year, month + 1, 0).day;
  return DateTime(year, month, day > lastDay ? lastDay : day);
}

/// Credit-card invoice per card for the selected month (keyed by card id).
///
/// If the card has a `closingDay`, the invoice covers the cycle
/// `(previous closing, this closing]`; otherwise it falls back to the calendar
/// month. Fetches a two-month window so a cycle spanning month boundaries is
/// fully covered.
final cardInvoiceProvider = FutureProvider<Map<String, double>>((ref) async {
  ref.watch(transactionsControllerProvider); // refresh on transaction changes
  final month = ref.watch(selectedMonthProvider);
  final accounts = ref.watch(accountsControllerProvider).asData?.value ?? [];
  final cards = accounts.where((a) => a.isCard).toList();
  if (cards.isEmpty) return {};

  final repo = ref.watch(transactionRepositoryProvider);
  final windowStart = DateTime(month.year, month.month - 1, 1);
  final windowEnd = DateTime(month.year, month.month + 1, 1);
  final txs = await repo.fetchBetween(windowStart, windowEnd);

  final result = <String, double>{};
  for (final card in cards) {
    final closing = card.closingDay;
    var sum = 0.0;
    for (final t in txs) {
      if (t.accountId != card.id || t.type != TxType.expense) continue;
      final d = DateTime(
          t.occurredOn.year, t.occurredOn.month, t.occurredOn.day);
      final bool inCycle;
      if (closing == null) {
        inCycle = d.year == month.year && d.month == month.month;
      } else {
        final thisClose = _clampedDay(month.year, month.month, closing);
        final prev = DateTime(month.year, month.month - 1, 1);
        final prevClose = _clampedDay(prev.year, prev.month, closing);
        inCycle = d.isAfter(prevClose) && !d.isAfter(thisClose);
      }
      if (inCycle) sum += t.amount;
    }
    result[card.id] = sum;
  }
  return result;
});
