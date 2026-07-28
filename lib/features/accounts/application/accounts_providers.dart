// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/accounts/data/accounts_repository.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// Income/expense on an account within the selected month.
class AccountMonth {
  const AccountMonth({required this.income, required this.expense});
  final double income;
  final double expense;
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
  return {for (final id in ids) id: AccountMonth(income: income[id] ?? 0, expense: expense[id] ?? 0)};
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

/// The billing cycle of a credit card for a given [month]: the open cycle runs
/// `(prevClose, thisClose]`, the invoice falls due on [dueDate], and the "best
/// day to buy" ([bestPurchaseDay]) is the day right after closing (a purchase
/// then lands on the *next* invoice, maximizing the interest-free float).
class CardCycle {
  const CardCycle({
    required this.prevClose,
    required this.thisClose,
    required this.dueDate,
    required this.bestPurchaseDay,
  });

  final DateTime prevClose;
  final DateTime thisClose;
  final DateTime dueDate;
  final int bestPurchaseDay;

  /// Whether an expense dated [d] belongs to this cycle.
  bool contains(DateTime d) {
    final day = DateTime(d.year, d.month, d.day);
    return day.isAfter(prevClose) && !day.isAfter(thisClose);
  }
}

/// Resolves a card's cycle for [month]. Falls back to the calendar month when
/// the card has no [Account.closingDay] set.
CardCycle cardCycleFor(Account card, DateTime month) {
  final closing = card.closingDay;
  if (closing == null) {
    final thisClose = DateTime(month.year, month.month + 1, 0); // month end
    final prevClose = DateTime(month.year, month.month, 0); // prev month end
    return CardCycle(prevClose: prevClose, thisClose: thisClose, dueDate: thisClose, bestPurchaseDay: 1);
  }
  final thisClose = _clampedDay(month.year, month.month, closing);
  final prev = DateTime(month.year, month.month - 1, 1);
  final prevClose = _clampedDay(prev.year, prev.month, closing);

  // Due date: the first `dueDay` strictly after closing (may roll to next month).
  final dueDay = card.dueDay ?? closing;
  var dueDate = _clampedDay(thisClose.year, thisClose.month, dueDay);
  if (!dueDate.isAfter(thisClose)) {
    dueDate = _clampedDay(thisClose.year, thisClose.month + 1, dueDay);
  }

  final lastDay = DateTime(month.year, month.month + 1, 0).day;
  final bestPurchaseDay = closing >= lastDay ? 1 : closing + 1;

  return CardCycle(prevClose: prevClose, thisClose: thisClose, dueDate: dueDate, bestPurchaseDay: bestPurchaseDay);
}

/// Whether a card's current invoice is still open (accumulating purchases) or
/// has already closed (awaiting payment on the due date).
enum CardStatus { open, closed }

/// A card's real-time cycle status as of a given day: whether the invoice is
/// [CardStatus.open] or [CardStatus.closed], plus the upcoming closing date of
/// the invoice that is open now and the due date of the invoice currently owed.
class CardStatusInfo {
  const CardStatusInfo({
    required this.status,
    required this.closingDate,
    required this.dueDate,
    required this.daysToClose,
    required this.daysToDue,
  });

  final CardStatus status;
  final DateTime closingDate;
  final DateTime dueDate;
  final int daysToClose;
  final int daysToDue;
}

/// Resolves whether [card]'s invoice is open or closed as of [today]. Returns
/// null when the card has no closing/due day configured. The invoice is "open"
/// while purchases still land on it (on/before its closing date); once it
/// closes it stays "closed" until the due date passes, after which next month's
/// invoice becomes the open one. All day counts are >= 0.
///
/// [dueDate] is always the invoice the user actually OWES next, which is not
/// necessarily the one currently accumulating: when `dueDay <= closingDay` the
/// due date rolls into the following month, so an already-closed invoice stays
/// unpaid while a newer one is open (see the previous-cycle check below).
CardStatusInfo? cardStatusNow(Account card, DateTime today) {
  if (!card.isCard || card.closingDay == null || card.dueDay == null) {
    return null;
  }
  final t = DateTime(today.year, today.month, today.day);
  final thisCycle = cardCycleFor(card, DateTime(t.year, t.month));
  final prevCycle = cardCycleFor(card, DateTime(t.year, t.month - 1));

  // The closing date of whichever invoice is accumulating purchases right now.
  DateTime openClosingDate() => t.isAfter(thisCycle.thisClose)
      ? cardCycleFor(card, DateTime(t.year, t.month + 1)).thisClose
      : thisCycle.thisClose;

  // The PREVIOUS invoice closed but its due date hasn't passed — that is the
  // bill the user owes, even though this month's invoice is already open again.
  // Card closing on the 25th, due on the 5th: on August 3rd the payment is two
  // days away while August's invoice keeps accumulating. Checking only the
  // current cycle would report "open, due Sep 5" and hide the Aug 5 payment.
  if (t.isAfter(prevCycle.thisClose) && !t.isAfter(prevCycle.dueDate)) {
    final closing = openClosingDate();
    return CardStatusInfo(
      status: CardStatus.closed,
      closingDate: closing,
      dueDate: prevCycle.dueDate,
      daysToClose: closing.difference(t).inDays,
      daysToDue: prevCycle.dueDate.difference(t).inDays,
    );
  }

  // Still accumulating on this month's invoice → open.
  if (!t.isAfter(thisCycle.thisClose)) {
    return CardStatusInfo(
      status: CardStatus.open,
      closingDate: thisCycle.thisClose,
      dueDate: thisCycle.dueDate,
      daysToClose: thisCycle.thisClose.difference(t).inDays,
      daysToDue: thisCycle.dueDate.difference(t).inDays,
    );
  }
  // This month's invoice has closed. Still awaiting its payment → closed.
  if (!t.isAfter(thisCycle.dueDate)) {
    final next = cardCycleFor(card, DateTime(t.year, t.month + 1));
    return CardStatusInfo(
      status: CardStatus.closed,
      closingDate: next.thisClose,
      dueDate: thisCycle.dueDate,
      daysToClose: next.thisClose.difference(t).inDays,
      daysToDue: thisCycle.dueDate.difference(t).inDays,
    );
  }
  // Past the due date → next month's invoice is the one open now.
  final next = cardCycleFor(card, DateTime(t.year, t.month + 1));
  return CardStatusInfo(
    status: CardStatus.open,
    closingDate: next.thisClose,
    dueDate: next.dueDate,
    daysToClose: next.thisClose.difference(t).inDays,
    daysToDue: next.dueDate.difference(t).inDays,
  );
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
    final cycle = cardCycleFor(card, month);
    var sum = 0.0;
    for (final t in txs) {
      if (t.accountId != card.id || t.type != TxType.expense) continue;
      if (cycle.contains(t.occurredOn)) sum += t.amount;
    }
    result[card.id] = sum;
  }
  return result;
});

/// A card's invoice for the selected month: the cycle, its total, and the
/// expense transactions that make it up (newest first). Backs the invoice sheet.
class CardInvoice {
  const CardInvoice({required this.cycle, required this.total, required this.txs});

  final CardCycle cycle;
  final double total;
  final List<Tx> txs;
}

/// Detailed invoice for a single card in the selected month's cycle. Reuses the
/// same window + cycle math as [cardInvoiceProvider], but also returns the rows.
final cardInvoiceDetailProvider = FutureProvider.family<CardInvoice, String>((ref, cardId) async {
  ref.watch(transactionsControllerProvider); // refresh on transaction changes
  final month = ref.watch(selectedMonthProvider);
  final card = ref.watch(accountLookupProvider)[cardId];
  if (card == null) {
    // Card deleted while the sheet is open: return an empty calendar-month cycle.
    final thisClose = DateTime(month.year, month.month + 1, 0);
    return CardInvoice(
      cycle: CardCycle(
        prevClose: DateTime(month.year, month.month, 0),
        thisClose: thisClose,
        dueDate: thisClose,
        bestPurchaseDay: 1,
      ),
      total: 0,
      txs: const [],
    );
  }

  final cycle = cardCycleFor(card, month);
  final repo = ref.watch(transactionRepositoryProvider);
  final windowStart = DateTime(month.year, month.month - 1, 1);
  final windowEnd = DateTime(month.year, month.month + 1, 1);
  final txs = await repo.fetchBetween(windowStart, windowEnd);

  final cycleTxs = [
    for (final t in txs)
      if (t.accountId == cardId && t.type == TxType.expense && cycle.contains(t.occurredOn)) t,
  ]..sort((a, b) => b.occurredOn.compareTo(a.occurredOn));
  final total = cycleTxs.fold<double>(0, (s, t) => s + t.amount);

  return CardInvoice(cycle: cycle, total: total, txs: cycleTxs);
});
