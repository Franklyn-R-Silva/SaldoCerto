// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/domain/models/budget_method.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/profile/domain/models/profile.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

enum InsightSeverity { warning, success, info }

/// The kind of insight; the localized title/description are resolved in the UI
/// (see `insights_screen.dart`) from this type + the numeric params below.
enum InsightType {
  limitExceeded,
  limitWarning,
  upcomingBills,
  expenseOverIncome,
  lowSavings,
  bucketOverTarget,
  healthySavings,
  duplicateIncome,
  atypicalExpense,
  allGood,
}

class InsightCardData {
  const InsightCardData({
    required this.id,
    required this.type,
    required this.severity,
    required this.icon,
    this.categoryName,
    this.itemLabel,
    this.amount,
    this.amount2,
    this.percent,
    this.count,
    this.bucket,
  });

  final String id;
  final InsightType type;
  final InsightSeverity severity;
  final IconData icon;

  // Params for the localized message (money is pre-formatted, locale-agnostic).
  final String? categoryName;

  /// Free-text label of a specific transaction (e.g. the purchase description),
  /// used by [InsightType.atypicalExpense]. Kept separate from [categoryName].
  final String? itemLabel;
  final String? amount;
  final String? amount2;
  final int? percent;
  final int? count;

  /// The 50/30/20 bucket this insight is about (its localized name is resolved
  /// in the UI). Only set for [InsightType.bucketOverTarget].
  final CategoryBucket? bucket;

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
      case InsightType.lowSavings:
        return l10n.insightLowSavingsTitle;
      case InsightType.bucketOverTarget:
        return l10n.insightBucketOverTargetTitle(_bucketName(l10n));
      case InsightType.healthySavings:
        return l10n.insightHealthySavingsTitle;
      case InsightType.duplicateIncome:
        return l10n.insightDuplicateIncomeTitle;
      case InsightType.atypicalExpense:
        return l10n.insightAtypicalExpenseTitle(categoryName ?? '');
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
      case InsightType.lowSavings:
        return l10n.insightLowSavingsDesc(percent ?? 0);
      case InsightType.bucketOverTarget:
        return l10n.insightBucketOverTargetDesc(_bucketName(l10n), percent ?? 0, count ?? 0);
      case InsightType.healthySavings:
        return l10n.insightHealthySavingsDesc(percent ?? 0);
      case InsightType.duplicateIncome:
        return l10n.insightDuplicateIncomeDesc(amount ?? '');
      case InsightType.atypicalExpense:
        return l10n.insightAtypicalExpenseDesc(itemLabel ?? '', amount ?? '', count ?? 0, amount2 ?? '');
      case InsightType.allGood:
        return l10n.insightAllGoodDesc;
    }
  }

  String _bucketName(AppLocalizations l10n) {
    switch (bucket) {
      case CategoryBucket.needs:
        return l10n.bucketNeeds;
      case CategoryBucket.wants:
        return l10n.bucketWants;
      case CategoryBucket.savings:
        return l10n.bucketSavings;
      case null:
        return '';
    }
  }
}

final insightsControllerProvider = Provider<List<InsightCardData>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? const <Tx>[];
  final categories = ref.watch(categoriesControllerProvider).asData?.value ?? [];
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  final profile = ref.watch(profileProvider).asData?.value;

  // Rollover widens the category's effective budget on the dashboard; without
  // it here, the assistant would flag "limite estourado" (limit exceeded) on
  // spending the budget card shows as within the limit.
  final rollover = ref.watch(categoryRolloverProvider).asData?.value ?? const <String, double>{};

  return buildInsights(
    month: month,
    now: DateTime.now(),
    txs: txs,
    categories: categories,
    bills: bills,
    profile: profile,
    rollover: rollover,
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
  Map<String, double> rollover = const {},
}) {
  final insights = <InsightCardData>[];

  // 1. Check category budget limits. Category usage = variable expenses
  // (transactions) + active fixed bills, matching the dashboard's
  // categorySpendProvider — otherwise a category funded by a fixed bill would
  // show over budget on the dashboard but never trigger an insight here.
  //
  // The comparison base is the EFFECTIVE budget (limit + rollover), the same
  // `CategorySpend.available` the dashboard bars and `budgetAlertForExpense`
  // use. Measuring against the bare limit made the assistant contradict the
  // budget card: leftover carried from last month showed the category inside
  // its budget there and "limite estourado" here, for the very same spend.
  for (final cat in categories) {
    if (cat.monthlyLimit <= 0) continue;
    final available = cat.monthlyLimit + (rollover[cat.id] ?? 0);
    if (available <= 0) continue;
    final txSpent = txs
        .where((t) => t.categoryId == cat.id && t.type == TxType.expense && !t.isTransfer)
        .fold<double>(0, (sum, t) => sum + t.amount);
    final billSpent = bills
        .where((b) => b.isExpense && b.categoryId == cat.id && b.isActiveInMonth(month))
        .fold<double>(0, (sum, b) => sum + b.amount);
    final spent = txSpent + billSpent;

    final ratio = spent / available;
    if (ratio >= 1.0) {
      insights.add(
        InsightCardData(
          id: 'limit_exceeded_${cat.id}',
          type: InsightType.limitExceeded,
          severity: InsightSeverity.warning,
          icon: Icons.error_outline_rounded,
          categoryName: cat.name,
          amount: Formatters.money(spent),
          amount2: Formatters.money(available),
        ),
      );
    } else if (ratio >= 0.8) {
      insights.add(
        InsightCardData(
          id: 'limit_warning_${cat.id}',
          type: InsightType.limitWarning,
          severity: InsightSeverity.warning,
          icon: Icons.warning_amber_rounded,
          categoryName: cat.name,
          amount: Formatters.money(spent),
          percent: (ratio * 100).round(),
        ),
      );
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
      final totalAmount = upcoming.fold<double>(0, (sum, b) => sum + b.amount);
      insights.add(
        InsightCardData(
          id: 'upcoming_bills',
          type: InsightType.upcomingBills,
          severity: InsightSeverity.info,
          icon: Icons.event_available_rounded,
          count: upcoming.length,
          amount: Formatters.money(totalAmount),
        ),
      );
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
    final savingsRatePct = ((1 - expenseRatio) * 100).round();
    if (expenseRatio > 1.0) {
      insights.add(
        InsightCardData(
          id: 'expense_over_income',
          type: InsightType.expenseOverIncome,
          severity: InsightSeverity.warning,
          icon: Icons.trending_down_rounded,
          amount: Formatters.money(totalExpense),
          amount2: Formatters.money(effectiveIncome),
        ),
      );
    } else if (expenseRatio >= 0.9 && totalExpense > 0) {
      // Saving between 0% and 10% of income — positive, but thin. Nudge toward
      // the 20% of the 50/30/20 rule.
      insights.add(
        InsightCardData(
          id: 'low_savings',
          type: InsightType.lowSavings,
          severity: InsightSeverity.info,
          icon: Icons.savings_outlined,
          percent: savingsRatePct < 0 ? 0 : savingsRatePct,
        ),
      );
    } else if (expenseRatio <= 0.7 && totalExpense > 0) {
      insights.add(
        InsightCardData(
          id: 'healthy_savings',
          type: InsightType.healthySavings,
          severity: InsightSeverity.success,
          icon: Icons.verified_rounded,
          percent: (expenseRatio * 100).round(),
        ),
      );
    }
  }

  // 4. 50/30/20 buckets: warn when Needs or Wants is over its share of income.
  // Only for users who classify categories (i.e. use the method); Savings is
  // never flagged (saving MORE than 20% is good, not a problem). Bucket usage =
  // variable expenses + active fixed bills, matching the dashboard's bars.
  //
  // The target base is salary + recurring income (NOT effectiveIncome), so a
  // one-off logged income doesn't inflate the 50/30/20 targets for the month —
  // matching the dashboard's bucketSummaryProvider (budgetBaseIncomeProvider).
  final bucketBaseIncome = monthlySalary + billIncome;
  if (bucketBaseIncome > 0 && categories.any((c) => c.bucket != null)) {
    final spentByBucket = <CategoryBucket, double>{};
    for (final cat in categories) {
      final bucket = cat.bucket;
      if (bucket == null) continue;
      final txSpent = txs
          .where((t) => t.categoryId == cat.id && t.type == TxType.expense && !t.isTransfer)
          .fold<double>(0, (sum, t) => sum + t.amount);
      final billSpent = bills
          .where((b) => b.isExpense && b.categoryId == cat.id && b.isActiveInMonth(month))
          .fold<double>(0, (sum, b) => sum + b.amount);
      spentByBucket[bucket] = (spentByBucket[bucket] ?? 0) + txSpent + billSpent;
    }

    // Surface only the single worst overshoot (by amount over target) so the
    // assistant stays focused instead of stacking three cards.
    CategoryBucket? worst;
    var worstOver = 0.0;
    for (final bucket in [CategoryBucket.needs, CategoryBucket.wants]) {
      final target = (kBucketShare[bucket] ?? 0) * bucketBaseIncome;
      final over = (spentByBucket[bucket] ?? 0) - target;
      if (over > 0 && over > worstOver) {
        worstOver = over;
        worst = bucket;
      }
    }
    if (worst != null) {
      insights.add(
        InsightCardData(
          id: 'bucket_over_${worst.name}',
          type: InsightType.bucketOverTarget,
          severity: InsightSeverity.warning,
          icon: Icons.pie_chart_outline_rounded,
          bucket: worst,
          percent: (spentByBucket[worst]! / bucketBaseIncome * 100).round(),
          count: ((kBucketShare[worst] ?? 0) * 100).round(),
        ),
      );
    }
  }

  // 5. Possible double-counted income: the profile salary is already counted as
  // income, so a recurring income entry close to it (a "Salário" bill on top of
  // the profile salary) likely double-counts the same money and inflates the
  // balance. Gentle info nudge; only recurring income (the common culprit), not
  // one-off entries. Within 5% of the salary counts as "close".
  if (monthlySalary > 0) {
    for (final b in bills) {
      if (!b.isIncome || !b.isActiveInMonth(month)) continue;
      if ((b.amount - monthlySalary).abs() <= monthlySalary * 0.05) {
        insights.add(
          InsightCardData(
            id: 'duplicate_income',
            type: InsightType.duplicateIncome,
            severity: InsightSeverity.info,
            icon: Icons.copy_all_rounded,
            amount: Formatters.money(b.amount),
          ),
        );
        break; // one nudge is enough
      }
    }
  }

  // 6. Atypical expense: a single purchase that is >= 3x the category's average
  // for the month. Same rule the assistant exposes via assistant_anomalias, now
  // surfaced as an on-screen card. Needs at least 3 variable expenses in the
  // category for the average to mean anything, and we show only the single most
  // extreme outlier (highest multiple) so the screen doesn't stack cards.
  {
    final catName = {for (final c in categories) c.id: c.name};
    final spentByCat = <String, List<Tx>>{};
    for (final t in txs) {
      if (t.type != TxType.expense || t.isTransfer) continue;
      final cid = t.categoryId;
      if (cid == null) continue;
      (spentByCat[cid] ??= <Tx>[]).add(t);
    }

    Tx? worstTx;
    var worstAvg = 0.0;
    var worstRatio = 0.0;
    for (final entry in spentByCat.entries) {
      final list = entry.value;
      if (list.length < 3) continue;
      final total = list.fold<double>(0, (sum, t) => sum + t.amount);
      final avg = total / list.length;
      if (avg <= 0) continue;
      for (final t in list) {
        final ratio = t.amount / avg;
        if (ratio >= 3.0 && ratio > worstRatio) {
          worstRatio = ratio;
          worstAvg = avg;
          worstTx = t;
        }
      }
    }

    if (worstTx != null) {
      final label = worstTx.description.trim().isEmpty
          ? (catName[worstTx.categoryId] ?? '')
          : worstTx.description.trim();
      insights.add(
        InsightCardData(
          id: 'atypical_expense_${worstTx.id}',
          type: InsightType.atypicalExpense,
          severity: InsightSeverity.warning,
          icon: Icons.query_stats_rounded,
          categoryName: catName[worstTx.categoryId] ?? '',
          itemLabel: label,
          amount: Formatters.money(worstTx.amount),
          amount2: Formatters.money(worstAvg),
          count: worstRatio.round(),
        ),
      );
    }
  }

  // If no specific insights generated, add a welcoming assistant tip
  if (insights.isEmpty) {
    insights.add(
      const InsightCardData(
        id: 'all_good',
        type: InsightType.allGood,
        severity: InsightSeverity.success,
        icon: Icons.auto_awesome_rounded,
      ),
    );
  }

  return insights;
}
