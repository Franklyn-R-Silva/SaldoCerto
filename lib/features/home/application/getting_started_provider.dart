// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/session/account_scoped_flag.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/goals/application/goals_controller.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';

/// Whether the account has ever logged a transaction (any month).
///
/// A dedicated existence check — the month-scoped [transactionsControllerProvider]
/// would flip to "none" whenever the user browses an empty month, making the
/// checklist flicker. Cheap: fetches at most one row (and mirrors it offline).
/// Re-runs on account change and after any add/remove.
final hasAnyTransactionProvider = FutureProvider<bool>((ref) async {
  ref.watch(authUserIdProvider);
  ref.watch(transactionsControllerProvider); // re-check after add/remove
  final txs = await ref.watch(transactionRepositoryProvider).fetchAll(limit: 1);
  return txs.isNotEmpty;
});

/// Progress of the four "getting started" activation steps. Pure/immutable so
/// the completion logic is unit-testable without Riverpod.
class GettingStartedState {
  const GettingStartedState({
    required this.hasTransaction,
    required this.hasBudget,
    required this.hasRecurring,
    required this.hasGoal,
  });

  /// Logged at least one transaction.
  final bool hasTransaction;

  /// Set a monthly limit on at least one category (onboarding seeds categories
  /// with limit 0, so this is genuinely "created a budget", not just "has one").
  final bool hasBudget;

  /// Added at least one recurring bill.
  final bool hasRecurring;

  /// Created at least one savings goal.
  final bool hasGoal;

  /// Total number of steps in the checklist.
  static const total = 4;

  /// How many steps are done.
  int get done => (hasTransaction ? 1 : 0) + (hasBudget ? 1 : 0) + (hasRecurring ? 1 : 0) + (hasGoal ? 1 : 0);

  /// True once every step is complete — the card then retires itself.
  bool get allDone => done == total;
}

/// The activation checklist state, or `null` while the underlying data is still
/// loading — so an established user (who has everything) never sees a "0/4"
/// flash before the real counts arrive.
final gettingStartedProvider = Provider<GettingStartedState?>((ref) {
  final txAsync = ref.watch(hasAnyTransactionProvider);
  final catsAsync = ref.watch(categoriesControllerProvider);
  final billsAsync = ref.watch(recurringControllerProvider);
  final goalsAsync = ref.watch(goalsControllerProvider);

  // Wait until every source has a value; otherwise the defaults would read as
  // "nothing done yet" and briefly show the card to users who are past it.
  if (!txAsync.hasValue || !catsAsync.hasValue || !billsAsync.hasValue || !goalsAsync.hasValue) {
    return null;
  }

  return GettingStartedState(
    hasTransaction: txAsync.value!,
    hasBudget: catsAsync.value!.any((c) => c.monthlyLimit > 0),
    hasRecurring: billsAsync.value!.isNotEmpty,
    hasGoal: goalsAsync.value!.isNotEmpty,
  );
});

/// Whether the user dismissed the "Primeiros passos" card. Per-account (see
/// [AccountScopedFlag]) so dismissing it on one account doesn't hide it for
/// another on the same device.
final gettingStartedDismissedProvider = NotifierProvider<GettingStartedDismissed, bool?>(GettingStartedDismissed.new);

class GettingStartedDismissed extends AccountScopedFlag {
  @override
  String get baseKey => 'getting_started_dismissed';

  /// Hides the card for good on this account.
  Future<void> dismiss() => markSeen();
}
