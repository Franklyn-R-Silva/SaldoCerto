// Dart imports:
import 'dart:math' as math;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/domain/models/budget_method.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// Monthly salary from the profile.
final salaryProvider = Provider<double>((ref) {
  return ref.watch(profileProvider).asData?.value.monthlySalary ?? 0;
});

/// Fixed expense bills committed in the selected month (respects pause + period).
/// Recurring income entries are excluded here (see [fixedIncomeProvider]).
final fixedBillsProvider = Provider<double>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  return bills.where((b) => b.isExpense && b.isActiveInMonth(month)).fold<double>(0, (sum, b) => sum + b.amount);
});

/// Recurring income committed in the selected month (respects pause + period).
final fixedIncomeProvider = Provider<double>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  return bills.where((b) => b.isIncome && b.isActiveInMonth(month)).fold<double>(0, (sum, b) => sum + b.amount);
});

/// Variable spending: expense transactions in the selected month.
/// Transfer legs are excluded — moving money between wallets is not spending.
final totalSpentProvider = Provider<double>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? [];
  return txs.where((t) => t.type == TxType.expense && !t.isTransfer).fold<double>(0, (sum, t) => sum + t.amount);
});

/// Whether the selected month is the current calendar month (so "today" and
/// "this week" figures are meaningful).
final isCurrentMonthProvider = Provider<bool>((ref) {
  final selected = ref.watch(selectedMonthProvider);
  final now = DateTime.now();
  return selected.year == now.year && selected.month == now.month;
});

/// Transactions in the current week window (Mon–Sun), fetched by PURCHASE date
/// (occurred_on) — NOT by competence. "Today" and "this week" are about real
/// spending days, so they must include a card purchase made today even when it
/// lands on next month's invoice, and must not under-count at the month boundary
/// (the selected-month list only holds one month's competence). Refetches when
/// transactions change.
final currentWeekTxProvider = FutureProvider<List<Tx>>((ref) async {
  ref.watch(transactionsControllerProvider); // refresh on any tx change
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final weekStart = today.subtract(Duration(days: now.weekday - 1));
  final weekEnd = weekStart.add(const Duration(days: 7));
  return ref.watch(transactionRepositoryProvider).fetchBetween(weekStart, weekEnd);
});

/// Expenses dated today.
final todaySpentProvider = Provider<double>((ref) {
  final txs = ref.watch(currentWeekTxProvider).asData?.value ?? const [];
  final now = DateTime.now();
  bool isToday(DateTime d) => d.year == now.year && d.month == now.month && d.day == now.day;
  return txs
      .where((t) => t.type == TxType.expense && !t.isTransfer && isToday(t.occurredOn))
      .fold<double>(0, (sum, t) => sum + t.amount);
});

/// Expenses in the current week (Monday–Sunday).
final weekSpentProvider = Provider<double>((ref) {
  final txs = ref.watch(currentWeekTxProvider).asData?.value ?? const [];
  return txs.where((t) => t.type == TxType.expense && !t.isTransfer).fold<double>(0, (sum, t) => sum + t.amount);
});

/// Extra income logged as transactions in the selected month (on top of salary).
/// Transfer legs are excluded — the destination side of a transfer is not income.
final extraIncomeProvider = Provider<double>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? [];
  return txs.where((t) => t.type == TxType.income && !t.isTransfer).fold<double>(0, (sum, t) => sum + t.amount);
});

/// Salary + extra income (transactions) + recurring income for the month.
final totalIncomeProvider = Provider<double>((ref) {
  return ref.watch(salaryProvider) + ref.watch(extraIncomeProvider) + ref.watch(fixedIncomeProvider);
});

/// Income base for the 50/30/20 method: salary + recurring income only,
/// EXCLUDING one-off logged income (a gift, a bonus, a refund). The 50/30/20
/// rule budgets *recurring* net income, so its targets must stay stable month to
/// month — folding a windfall into the base would balloon all three targets that
/// month and make Needs/Wants look "within target" on an atypical month. Cash-
/// flow figures (balance, savings rate) still use [totalIncomeProvider].
final budgetBaseIncomeProvider = Provider<double>((ref) {
  return ref.watch(salaryProvider) + ref.watch(fixedIncomeProvider);
});

/// What's left after the committed fixed bills AND the variable spending.
/// remaining = income − fixed bills − variable expenses.
final remainingProvider = Provider<double>((ref) {
  return ref.watch(totalIncomeProvider) - ref.watch(fixedBillsProvider) - ref.watch(totalSpentProvider);
});

/// End-of-month projection at the current spending pace.
class MonthForecast {
  const MonthForecast({required this.projectedBalance, required this.projectedSpend, required this.daysLeft});

  /// Projected leftover at month end (income − projected total expenses).
  final double projectedBalance;

  /// Projected total expenses by month end (fixed bills + extrapolated variable).
  final double projectedSpend;
  final int daysLeft;

  bool get negative => projectedBalance < 0;
}

/// Projects how the CURRENT month will end: it extrapolates the month-to-date
/// VARIABLE spending at the same daily pace to the last day, adds the fixed bills
/// (which fall due in full regardless of pace) and subtracts from income. Null
/// when not viewing the current month or when there is no income to project.
final monthForecastProvider = Provider<MonthForecast?>((ref) {
  if (!ref.watch(isCurrentMonthProvider)) return null;
  final income = ref.watch(totalIncomeProvider);
  if (income <= 0) return null;
  final now = DateTime.now();
  final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
  final realDay = now.day; // 1..daysInMonth
  // Floor the projection denominator at 3: on day 1–2 a single early expense
  // (e.g. rent on the 1st) divided by 1–2 days extrapolates to a wildly
  // inflated month-end spend and a false shortfall. daysLeft stays on the real
  // day so the countdown is accurate.
  final daysElapsed = math.max(realDay, 3);
  final projectedVariable = ref.watch(totalSpentProvider) / daysElapsed * daysInMonth;
  final projectedSpend = ref.watch(fixedBillsProvider) + projectedVariable;
  return MonthForecast(
    projectedBalance: income - projectedSpend,
    projectedSpend: projectedSpend,
    daysLeft: daysInMonth - realDay,
  );
});

/// The "how much can I spend today" figure — the app's opinionated answer to
/// the one question a user actually has: *how much can I still spend today
/// without breaking the month?* It's the month's remaining balance spread over the days left
/// (today included), minus what was already spent today.
class SafeToSpend {
  const SafeToSpend({required this.perDay, required this.remainingToday, required this.overBudget});

  /// The daily allowance: the month's remaining balance ÷ days left (today
  /// included). 0 when there's nothing left to spread.
  final double perDay;

  /// What's still safe to spend *today*, after today's expenses:
  /// max(0, perDay − todaySpent). This is the hero number on the card and it
  /// drops as the user logs today's spending.
  final double remainingToday;

  /// The month is already in the red (remaining < 0) — the app says "no".
  final bool overBudget;
}

/// Pure computation behind [safeToSpendTodayProvider], split out so its edge
/// cases (over budget, last day, spent-past-the-allowance) are unit-testable
/// without depending on the wall clock. [daysLeftInclusive] counts today plus
/// the remaining days of the month and is floored at 1 (on the last day the
/// full remaining balance is spendable today).
SafeToSpend computeSafeToSpend({
  required double remaining,
  required double todaySpent,
  required int daysLeftInclusive,
}) {
  final days = math.max(1, daysLeftInclusive);
  final perDay = remaining <= 0 ? 0.0 : remaining / days;
  final remainingToday = math.max(0.0, perDay - todaySpent);
  return SafeToSpend(perDay: perDay, remainingToday: remainingToday, overBudget: remaining < 0);
}

/// The dashboard's "Saldo seguro hoje" figure. Null when not viewing the
/// current month or when there's no income to divide (mirrors
/// [monthForecastProvider]) so the card hides for a fresh user with no salary
/// yet. Derived over already account-scoped providers, so it needs no
/// re-keying of its own.
final safeToSpendTodayProvider = Provider<SafeToSpend?>((ref) {
  if (!ref.watch(isCurrentMonthProvider)) return null;
  if (ref.watch(totalIncomeProvider) <= 0) return null;
  final now = DateTime.now();
  final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
  final daysLeftInclusive = daysInMonth - now.day + 1;
  // `remaining` already has today's expenses taken out; add back the ones it
  // counted so the day's allowance is spread from the balance at the start of
  // the day, and today's spending is subtracted only once.
  final monthTxs = ref.watch(transactionsControllerProvider).asData?.value ?? const [];
  final countedToday = monthTxs
      .where(
        (t) =>
            t.type == TxType.expense &&
            !t.isTransfer &&
            t.occurredOn.year == now.year &&
            t.occurredOn.month == now.month &&
            t.occurredOn.day == now.day,
      )
      .fold<double>(0, (sum, t) => sum + t.amount);
  return computeSafeToSpend(
    remaining: ref.watch(remainingProvider) + countedToday,
    todaySpent: ref.watch(todaySpentProvider),
    daysLeftInclusive: daysLeftInclusive,
  );
});

/// Sum of all category monthly limits (how much of the salary is allocated).
final totalBudgetedProvider = Provider<double>((ref) {
  final cats = ref.watch(categoriesControllerProvider).asData?.value ?? [];
  return cats.fold<double>(0, (sum, c) => sum + c.monthlyLimit);
});

/// Salary not yet allocated to any category limit (can be negative if over-allocated).
final unbudgetedProvider = Provider<double>((ref) {
  return ref.watch(salaryProvider) - ref.watch(totalBudgetedProvider);
});

/// Expense total per category id (null key = uncategorized).
final spentByCategoryProvider = Provider<Map<String?, double>>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? [];
  final map = <String?, double>{};
  for (final t in txs.where((t) => t.type == TxType.expense && !t.isTransfer)) {
    map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
  }
  return map;
});

/// Fixed-bill total per category id for the selected month (null = uncategorized).
final billsByCategoryProvider = Provider<Map<String?, double>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  final map = <String?, double>{};
  for (final b in bills.where((b) => b.isExpense && b.isActiveInMonth(month))) {
    map[b.categoryId] = (map[b.categoryId] ?? 0) + b.amount;
  }
  return map;
});

/// A category paired with how much has been spent against it this month.
class CategorySpend {
  const CategorySpend({required this.category, required this.spent, this.rollover = 0});
  final Category category;
  final double spent;

  /// Leftover carried over from last month (0 unless rollover is enabled and
  /// the category was under budget). Adds to the effective budget.
  final double rollover;

  double get limit => category.monthlyLimit;

  /// Effective budget for the month: the limit plus any rolled-over leftover.
  double get available => limit + rollover;
  bool get hasLimit => limit > 0;
  double get remaining => available - spent;
  double get progress => available <= 0 ? 0 : (spent / available).clamp(0.0, 1.0).toDouble();
  bool get overBudget => available > 0 && spent > available;
}

/// Severity of a [budgetAlertForExpense] warning.
enum BudgetAlertLevel {
  /// The expense crosses 80% of the category budget (but not 100%).
  nearLimit,

  /// The expense pushes the category over its budget — into the red.
  overBudget,
}

/// The friction warning shown when logging an expense would push a category
/// past its budget — the "app that says no". See [budgetAlertForExpense].
class BudgetAlert {
  const BudgetAlert({
    required this.level,
    required this.categoryName,
    required this.overBy,
    required this.remainingAfter,
    required this.percentUsed,
  });

  final BudgetAlertLevel level;
  final String categoryName;

  /// How far into the red this expense pushes the category (0 for a near-limit
  /// warning; positive for an over-budget one).
  final double overBy;

  /// Budget left after this expense (negative when over budget).
  final double remainingAfter;

  /// Share of the budget used after this expense, as a whole percentage.
  final int percentUsed;
}

/// Returns a friction warning when adding [amount] to [spend] crosses the 80%
/// or 100% mark of the category budget *for the first time*. Null when the
/// category has no limit, the amount is non-positive, or the threshold was
/// already crossed before this expense — so we prompt on the crossing, not on
/// every later add once the user has already acknowledged it.
BudgetAlert? budgetAlertForExpense({required CategorySpend spend, required double amount}) {
  if (!spend.hasLimit || amount <= 0) return null;
  final available = spend.available;
  if (available <= 0) return null;
  final before = spend.spent;
  final after = before + amount;
  final beforeRatio = before / available;
  final afterRatio = after / available;

  // Over budget: this expense tips the category past 100% (it wasn't already).
  if (afterRatio > 1.0 && beforeRatio <= 1.0) {
    return BudgetAlert(
      level: BudgetAlertLevel.overBudget,
      categoryName: spend.category.name,
      overBy: after - available,
      remainingAfter: available - after,
      percentUsed: (afterRatio * 100).round(),
    );
  }
  // Near limit: this expense tips the category past 80% (but not 100%).
  if (afterRatio >= 0.8 && beforeRatio < 0.8) {
    return BudgetAlert(
      level: BudgetAlertLevel.nearLimit,
      categoryName: spend.category.name,
      overBy: 0,
      remainingAfter: available - after,
      percentUsed: (afterRatio * 100).round(),
    );
  }
  return null;
}

/// Leftover carried into the selected month per category (keyed by category id),
/// for categories with rollover enabled. Rollover = max(0, limit − last month's
/// spend), where spend = expense transactions + active fixed bills, matching
/// [categorySpendProvider]. Single-month lookback (does not chain). Refreshes
/// when transactions, bills, or categories change.
final categoryRolloverProvider = FutureProvider<Map<String, double>>((ref) async {
  // Re-key on the account so a fast log-out → log-in re-runs immediately instead
  // of serving the previous account's rollover map from the cached asData while
  // the downstream controllers are still in AsyncLoading (account-isolation bug).
  ref.watch(authUserIdProvider);
  ref.watch(transactionsControllerProvider); // refresh on transaction changes
  final categories = ref.watch(categoriesControllerProvider).asData?.value ?? [];
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  final rolloverCats = categories.where((c) => c.rolloverEnabled).toList();
  if (rolloverCats.isEmpty) return {};

  final month = ref.watch(selectedMonthProvider);
  final prev = DateTime(month.year, month.month - 1, 1);

  // Last month's variable spend per category (expense transactions).
  final repo = ref.watch(transactionRepositoryProvider);
  final txs = await repo.fetchForMonth(MonthRange(prev));
  final prevSpend = <String, double>{};
  for (final t in txs.where((t) => t.type == TxType.expense && !t.isTransfer)) {
    final id = t.categoryId;
    if (id == null) continue;
    prevSpend[id] = (prevSpend[id] ?? 0) + t.amount;
  }
  // Plus last month's active fixed expense bills per category.
  for (final b in bills.where((b) => b.isExpense && b.isActiveInMonth(prev))) {
    final id = b.categoryId;
    if (id == null) continue;
    prevSpend[id] = (prevSpend[id] ?? 0) + b.amount;
  }

  return {
    for (final c in rolloverCats)
      // Created this month or later: there is no previous month to carry from.
      c.id: (c.createdAt?.isBefore(month) ?? true) ? math.max(0.0, c.monthlyLimit - (prevSpend[c.id] ?? 0)) : 0.0,
  };
});

/// Categories joined with their month-to-date spend, for the dashboard chart
/// and the budget list.
/// Category usage = variable expenses (transactions) + its active fixed bills,
/// so the budget reflects the real monthly commitment per category.
final categorySpendProvider = Provider<List<CategorySpend>>((ref) {
  final categories = ref.watch(categoriesControllerProvider).asData?.value ?? [];
  final spent = ref.watch(spentByCategoryProvider);
  final bills = ref.watch(billsByCategoryProvider);
  final rollover = ref.watch(categoryRolloverProvider).asData?.value ?? {};
  return [
    for (final c in categories)
      CategorySpend(category: c, spent: (spent[c.id] ?? 0) + (bills[c.id] ?? 0), rollover: rollover[c.id] ?? 0),
  ];
});

/// Net money moved INTO savings-type accounts in the selected month, via
/// transfers (deposits minus withdrawals). This is real saving — a transfer to a
/// savings wallet — that expense/spend providers deliberately ignore. It credits
/// the 50/30/20 "savings" bucket, which otherwise would only ever see money
/// logged as an *expense* in a savings category and so read near-zero for anyone
/// who saves the normal way (moving money aside). Floored at 0: a month where you
/// dipped into savings shows no savings progress rather than a negative bar.
final savingsInflowProvider = Provider<double>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? const [];
  final accounts = ref.watch(accountLookupProvider);
  var net = 0.0;
  for (final t in txs) {
    if (!t.isTransfer || t.accountId == null) continue;
    if (accounts[t.accountId]?.type != AccountType.savings) continue;
    // The income leg on a savings account is a deposit; the expense leg a
    // withdrawal.
    net += t.type == TxType.income ? t.amount : -t.amount;
  }
  return net < 0 ? 0 : net;
});

/// The 50/30/20 buckets with spend vs target, for the dashboard section. Sums
/// each classified category's spend into its bucket (unclassified excluded) and
/// compares against `share × recurring income`. The base is
/// [budgetBaseIncomeProvider] (salary + recurring income), NOT the month's total
/// income — one-off logged income (a bonus, a gift) must not inflate the targets,
/// or Needs/Wants would look "within target" on an atypical month and the base
/// would jump around as windfalls are logged. Reuses [categorySpendProvider], so
/// the bars match the rest of the dashboard (transactions + fixed bills +
/// rollover).
final bucketSummaryProvider = Provider<List<BucketSummary>>((ref) {
  final byBucket = <CategoryBucket, double>{};
  for (final s in ref.watch(categorySpendProvider)) {
    final bucket = s.category.bucket;
    if (bucket == null) continue;
    byBucket[bucket] = (byBucket[bucket] ?? 0) + s.spent;
  }
  // Credit real saving (transfers into savings accounts) to the savings bucket,
  // on top of anything logged as an expense in a savings category.
  byBucket[CategoryBucket.savings] = (byBucket[CategoryBucket.savings] ?? 0) + ref.watch(savingsInflowProvider);
  return summarize503020(income: ref.watch(budgetBaseIncomeProvider), spentByBucket: byBucket);
});
