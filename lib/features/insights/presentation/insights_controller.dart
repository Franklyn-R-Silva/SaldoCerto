// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../budget/domain/category.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/domain/profile.dart';
import '../../recurring/domain/recurring_bill.dart';
import '../../recurring/presentation/recurring_controller.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';

enum InsightSeverity { warning, success, info }

/// The kind of insight; the localized title/description are resolved in the UI
/// (see `insights_screen.dart`) from this type + the numeric params below.
enum InsightType {
  limitExceeded,
  limitWarning,
  upcomingBills,
  expenseOverIncome,
  healthySavings,
  allGood,
}

class InsightCardData {
  const InsightCardData({
    required this.id,
    required this.type,
    required this.severity,
    required this.icon,
    this.categoryName,
    this.amount,
    this.amount2,
    this.percent,
    this.count,
  });

  final String id;
  final InsightType type;
  final InsightSeverity severity;
  final IconData icon;

  // Params for the localized message (money is pre-formatted, locale-agnostic).
  final String? categoryName;
  final String? amount;
  final String? amount2;
  final int? percent;
  final int? count;

  String resolveTitle(AppLocalizations l10n) {
    switch (type) {
      case InsightType.limitExceeded:
        return l10n.insightLimitExceededTitle(categoryName ?? '');
      case InsightType.limitWarning:
        return l10n.insightLimitWarningTitle(categoryName ?? '');
      case InsightType.upcomingBills:
        return l10n.insightUpcomingBillsTitle(count ?? 0);
      case InsightType.expenseOverIncome:
        return l10n.insightExpenseOverIncomeTitle;
      case InsightType.healthySavings:
        return l10n.insightHealthySavingsTitle;
      case InsightType.allGood:
        return l10n.insightAllGoodTitle;
    }
  }

  String resolveDescription(AppLocalizations l10n) {
    switch (type) {
      case InsightType.limitExceeded:
        return l10n.insightLimitExceededDesc(amount ?? '', amount2 ?? '');
      case InsightType.limitWarning:
        return l10n.insightLimitWarningDesc(percent ?? 0, amount ?? '');
      case InsightType.upcomingBills:
        return l10n.insightUpcomingBillsDesc(amount ?? '');
      case InsightType.expenseOverIncome:
        return l10n.insightExpenseOverIncomeDesc(amount ?? '', amount2 ?? '');
      case InsightType.healthySavings:
        return l10n.insightHealthySavingsDesc(percent ?? 0);
      case InsightType.allGood:
        return l10n.insightAllGoodDesc;
    }
  }
}

final insightsControllerProvider = Provider<List<InsightCardData>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final txs =
      ref.watch(transactionsControllerProvider).asData?.value ?? const <Tx>[];
  final categories = ref.watch(categoriesControllerProvider).asData?.value ?? [];
  final bills =
      ref.watch(recurringControllerProvider).asData?.value ?? [];
  final profile = ref.watch(profileProvider).asData?.value;

  return buildInsights(
    month: month,
    now: DateTime.now(),
    txs: txs,
    categories: categories,
    bills: bills,
    profile: profile,
  );
});

/// Pure derivation of the assistant insights for [month], extracted from the
/// provider so it can be unit-tested without Riverpod. [now] is injected so the
/// "upcoming bills" rule is deterministic in tests.
@visibleForTesting
List<InsightCardData> buildInsights({
  required DateTime month,
  required DateTime now,
  required List<Tx> txs,
  required List<Category> categories,
  required List<RecurringBill> bills,
  required Profile? profile,
}) {
  final insights = <InsightCardData>[];

  // 1. Check category budget limits. Category usage = variable expenses
  // (transactions) + active fixed bills, matching the dashboard's
  // categorySpendProvider — otherwise a category funded by a fixed bill would
  // show over budget on the dashboard but never trigger an insight here.
  for (final cat in categories) {
    if (cat.monthlyLimit <= 0) continue;
    final txSpent = txs
        .where((t) =>
            t.categoryId == cat.id && t.type == TxType.expense && !t.isTransfer)
        .fold<double>(0, (sum, t) => sum + t.amount);
    final billSpent = bills
        .where((b) =>
            b.isExpense && b.categoryId == cat.id && b.isActiveInMonth(month))
        .fold<double>(0, (sum, b) => sum + b.amount);
    final spent = txSpent + billSpent;

    final ratio = spent / cat.monthlyLimit;
    if (ratio >= 1.0) {
      insights.add(InsightCardData(
        id: 'limit_exceeded_${cat.id}',
        type: InsightType.limitExceeded,
        severity: InsightSeverity.warning,
        icon: Icons.error_outline_rounded,
        categoryName: cat.name,
        amount: Formatters.money(spent),
        amount2: Formatters.money(cat.monthlyLimit),
      ));
    } else if (ratio >= 0.8) {
      insights.add(InsightCardData(
        id: 'limit_warning_${cat.id}',
        type: InsightType.limitWarning,
        severity: InsightSeverity.warning,
        icon: Icons.warning_amber_rounded,
        categoryName: cat.name,
        amount: Formatters.money(spent),
        percent: (ratio * 100).toInt(),
      ));
    }
  }

  // 2. Check upcoming recurring bills
  if (now.year == month.year && now.month == month.month) {
    final upcoming = bills.where((b) {
      if (!b.isExpense || !b.isActiveInMonth(month)) return false;
      final diff = b.dueDay - now.day;
      return diff >= 0 && diff <= 5;
    }).toList();

    if (upcoming.isNotEmpty) {
      final totalAmount =
          upcoming.fold<double>(0, (sum, b) => sum + b.amount);
      insights.add(InsightCardData(
        id: 'upcoming_bills',
        type: InsightType.upcomingBills,
        severity: InsightSeverity.info,
        icon: Icons.event_available_rounded,
        count: upcoming.length,
        amount: Formatters.money(totalAmount),
      ));
    }
  }

  // 3. Cashflow analysis. Income and expense use the SAME definition as the
  // dashboard, so the assistant never contradicts the balance card:
  //   income  = salary + logged income + active recurring income
  //   expense = logged expenses + active fixed bills
  // The old code used `income txns OR salary`, so logging any small income (a
  // gift, a refund) dropped the salary entirely and raised a false "expenses
  // above income" alarm; and it ignored fixed bills on the expense side.
  final txExpense = txs
      .where((t) => t.type == TxType.expense && !t.isTransfer)
      .fold<double>(0, (sum, t) => sum + t.amount);
  final billExpense = bills
      .where((b) => b.isExpense && b.isActiveInMonth(month))
      .fold<double>(0, (sum, b) => sum + b.amount);
  final totalExpense = txExpense + billExpense;

  final txIncome = txs
      .where((t) => t.type == TxType.income && !t.isTransfer)
      .fold<double>(0, (sum, t) => sum + t.amount);
  final billIncome = bills
      .where((b) => b.isIncome && b.isActiveInMonth(month))
      .fold<double>(0, (sum, b) => sum + b.amount);
  final monthlySalary = profile?.monthlySalary ?? 0;
  final effectiveIncome = monthlySalary + txIncome + billIncome;

  if (effectiveIncome > 0) {
    final expenseRatio = totalExpense / effectiveIncome;
    if (expenseRatio > 1.0) {
      insights.add(InsightCardData(
        id: 'expense_over_income',
        type: InsightType.expenseOverIncome,
        severity: InsightSeverity.warning,
        icon: Icons.trending_down_rounded,
        amount: Formatters.money(totalExpense),
        amount2: Formatters.money(effectiveIncome),
      ));
    } else if (expenseRatio <= 0.7 && totalExpense > 0) {
      insights.add(InsightCardData(
        id: 'healthy_savings',
        type: InsightType.healthySavings,
        severity: InsightSeverity.success,
        icon: Icons.verified_rounded,
        percent: (expenseRatio * 100).toInt(),
      ));
    }
  }

  // If no specific insights generated, add a welcoming assistant tip
  if (insights.isEmpty) {
    insights.add(const InsightCardData(
      id: 'all_good',
      type: InsightType.allGood,
      severity: InsightSeverity.success,
      icon: Icons.auto_awesome_rounded,
    ));
  }

  return insights;
}
