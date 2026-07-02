// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../profile/data/profile_repository.dart';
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
}

final insightsControllerProvider = Provider<List<InsightCardData>>((ref) {
  final month = ref.watch(selectedMonthProvider);
  final txs =
      ref.watch(transactionsControllerProvider).asData?.value ?? const <Tx>[];
  final categories = ref.watch(categoriesControllerProvider).asData?.value ?? [];
  final bills =
      ref.watch(recurringControllerProvider).asData?.value ?? [];
  final profile = ref.watch(profileProvider).asData?.value;

  final insights = <InsightCardData>[];

  // 1. Check category budget limits
  for (final cat in categories) {
    if (cat.monthlyLimit <= 0) continue;
    final spent = txs
        .where((t) => t.categoryId == cat.id && t.type == TxType.expense)
        .fold<double>(0, (sum, t) => sum + t.amount);

    final ratio = spent / cat.monthlyLimit;
    if (ratio >= 1.0) {
      insights.add(InsightCardData(
        id: 'limit_exceeded_${cat.id}',
        title: 'Orçamento estourado em ${cat.name}',
        description:
            'Você gastou ${Formatters.money(spent)}, superando o limite planejado de ${Formatters.money(cat.monthlyLimit)}.',
        severity: InsightSeverity.warning,
        icon: Icons.error_outline_rounded,
      ));
    } else if (ratio >= 0.8) {
      insights.add(InsightCardData(
        id: 'limit_warning_${cat.id}',
        title: 'Atenção ao limite de ${cat.name}',
        description:
            'Você já consumiu ${(ratio * 100).toInt()}% (${Formatters.money(spent)}) do seu orçamento mensal para esta categoria.',
        severity: InsightSeverity.warning,
        icon: Icons.warning_amber_rounded,
      ));
    }
  }

  // 2. Check upcoming recurring bills
  final now = DateTime.now();
  if (now.year == month.year && now.month == month.month) {
    final upcoming = bills.where((b) {
      if (!b.isActiveInMonth(month)) return false;
      final diff = b.dueDay - now.day;
      return diff >= 0 && diff <= 5;
    }).toList();

    if (upcoming.isNotEmpty) {
      final totalAmount =
          upcoming.fold<double>(0, (sum, b) => sum + b.amount);
      insights.add(InsightCardData(
        id: 'upcoming_bills',
        title: '${upcoming.length} conta(s) vencendo em breve',
        description:
            'Você tem contas fixas somando ${Formatters.money(totalAmount)} para vencer nos próximos 5 dias.',
        severity: InsightSeverity.info,
        icon: Icons.event_available_rounded,
      ));
    }
  }

  // 3. Cashflow analysis
  final totalExpense = txs
      .where((t) => t.type == TxType.expense)
      .fold<double>(0, (sum, t) => sum + t.amount);
  final totalIncome = txs
      .where((t) => t.type == TxType.income)
      .fold<double>(0, (sum, t) => sum + t.amount);
  final monthlySalary = profile?.monthlySalary ?? 0;
  final effectiveIncome = totalIncome > 0 ? totalIncome : monthlySalary;

  if (effectiveIncome > 0) {
    final expenseRatio = totalExpense / effectiveIncome;
    if (expenseRatio > 1.0) {
      insights.add(InsightCardData(
        id: 'expense_over_income',
        title: 'Gastos acima da receita',
        description:
            'Suas despesas neste mês (${Formatters.money(totalExpense)}) já superam sua renda cadastrada (${Formatters.money(effectiveIncome)}).',
        severity: InsightSeverity.warning,
        icon: Icons.trending_down_rounded,
      ));
    } else if (expenseRatio <= 0.7 && totalExpense > 0) {
      insights.add(InsightCardData(
        id: 'healthy_savings',
        title: 'Excelente saúde financeira',
        description:
            'Você comprometeu apenas ${(expenseRatio * 100).toInt()}% da sua renda até agora, mantendo margem segura para economias.',
        severity: InsightSeverity.success,
        icon: Icons.verified_rounded,
      ));
    }
  }

  // If no specific insights generated, add a welcoming assistant tip
  if (insights.isEmpty) {
    insights.add(const InsightCardData(
      id: 'all_good',
      title: 'Tudo sob controle!',
      description:
          'Seu fluxo de caixa e orçamentos estão dentro do planejado para este mês. Continue assim!',
      severity: InsightSeverity.success,
      icon: Icons.auto_awesome_rounded,
    ));
  }

  return insights;
});
