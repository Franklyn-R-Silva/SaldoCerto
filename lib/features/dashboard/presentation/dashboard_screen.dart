// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/account_form_sheet.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../insights/presentation/insights_controller.dart';
import '../../insights/presentation/insights_screen.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/edit_salary_sheet.dart';
import '../../recurring/presentation/recurring_controller.dart';
import '../../transactions/presentation/transactions_controller.dart';
import 'dashboard_providers.dart';
import 'widgets/balance_card.dart';
import 'widgets/spending_pie.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txsAsync = ref.watch(transactionsControllerProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(profileProvider);
        ref.invalidate(categoriesControllerProvider);
        ref.invalidate(recurringControllerProvider);
        ref.invalidate(accountsControllerProvider);
        ref.invalidate(transactionsControllerProvider);
        try {
          await Future.wait([
            ref.read(profileProvider.future),
            ref.read(categoriesControllerProvider.future),
            ref.read(recurringControllerProvider.future),
            ref.read(accountsControllerProvider.future),
            ref.read(transactionsControllerProvider.future),
          ]);
        } catch (_) {
          // Ignora erros para que o RefreshIndicator finalize e a UI mostre o erro.
        }
      },
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
        children: [
          const StaggeredItem(index: 0, child: MonthSwitcher()),
          const SizedBox(height: AppSpacing.sm),
          if (txsAsync.isLoading && !txsAsync.hasValue)
            const Padding(
              padding: EdgeInsets.only(top: AppSpacing.xl),
              child: LoadingView(),
            )
          else ...[
            const StaggeredItem(index: 1, child: _BalanceSection()),
            const SizedBox(height: AppSpacing.md),
            const StaggeredItem(index: 2, child: _SmartAssistantBanner()),
            const SizedBox(height: AppSpacing.sm),
            const StaggeredItem(index: 3, child: _PeriodSpending()),
            const StaggeredItem(index: 4, child: _CardsSection()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 5, child: SpendingPie()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 6, child: _BudgetProgressSection()),
          ],
        ],
      ),
    );
  }
}

class _SmartAssistantBanner extends ConsumerWidget {
  const _SmartAssistantBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final insights = ref.watch(insightsControllerProvider);
    if (insights.isEmpty) return const SizedBox.shrink();

    final top = insights.first;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = top.severity == InsightSeverity.warning
        ? AppColors.expense
        : (top.severity == InsightSeverity.success
            ? AppColors.income
            : scheme.primary);

    return AnimatedPressCard(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (_) => const InsightsScreen()),
      ),
      borderRadius: BorderRadius.circular(18),
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(top.icon, color: color, size: 20),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'DICA DO ASSISTENTE',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    top.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    top.description,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.arrow_forward_ios_rounded, color: color, size: 14),
          ],
        ),
      ),
    );
  }
}

class _BalanceSection extends ConsumerWidget {
  const _BalanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BalanceCard(
      remaining: ref.watch(remainingProvider),
      income: ref.watch(totalIncomeProvider),
      fixedBills: ref.watch(fixedBillsProvider),
      spent: ref.watch(totalSpentProvider),
      onEditSalary: () => showEditSalarySheet(context),
    );
  }
}

/// "Hoje" and "Esta semana" spending — only meaningful for the current month.
class _PeriodSpending extends ConsumerWidget {
  const _PeriodSpending();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isCurrentMonthProvider)) return const SizedBox.shrink();
    final today = ref.watch(todaySpentProvider);
    final week = ref.watch(weekSpentProvider);
    return Row(
      children: [
        Expanded(
          child: _PeriodCard(
            label: 'Gasto hoje',
            value: today,
            icon: Icons.today_rounded,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _PeriodCard(
            label: 'Esta semana',
            value: week,
            icon: Icons.date_range_rounded,
          ),
        ),
      ],
    );
  }
}

class _PeriodCard extends ConsumerWidget {
  const _PeriodCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final double value;
  final IconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isPrivate = ref.watch(privacyProvider);

    return AnimatedPressCard(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isPrivate
                    ? Text(
                        'R\$ •••••',
                        key: ValueKey('hidden_$label'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : AnimatedNumber(
                        key: ValueKey('visible_$label'),
                        value: value,
                        formatter: Formatters.money,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Credit cards with their month invoice and limit usage.
class _CardsSection extends ConsumerWidget {
  const _CardsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsControllerProvider).asData?.value ?? [];
    final cards = accounts.where((a) => a.isCard).toList();
    if (cards.isEmpty) return const SizedBox.shrink();

    final invoices = ref.watch(cardInvoiceProvider).asData?.value ?? const {};
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.credit_card_rounded,
                  size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Text(
                'Cartões de crédito',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final card in cards)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: _CardTile(
                card: card,
                invoice: invoices[card.id] ?? 0,
              ),
            ),
        ],
      ),
    );
  }
}

class _CardTile extends ConsumerWidget {
  const _CardTile({required this.card, required this.invoice});
  final Account card;
  final double invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = Color(card.colorValue);
    final limit = card.creditLimit ?? 0;
    final progress =
        limit <= 0 ? 0.0 : (invoice / limit).clamp(0.0, 1.0).toDouble();
    final over = limit > 0 && invoice > limit;
    final isPrivate = ref.watch(privacyProvider);

    return AnimatedPressCard(
      onTap: () => showAccountFormSheet(context, existing: card),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.credit_card_rounded, color: color, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      card.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('Fatura',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          )),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: isPrivate
                            ? Text(
                                'R\$ •••••',
                                key: ValueKey('hidden_${card.id}'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: over ? AppColors.expense : null,
                                ),
                              )
                            : AnimatedNumber(
                                key: ValueKey('visible_${card.id}'),
                                value: invoice,
                                formatter: Formatters.money,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                  color: over ? AppColors.expense : null,
                                ),
                              ),
                      ),
                    ],
                  ),
                ],
              ),
              if (limit > 0) ...[
                const SizedBox(height: AppSpacing.md),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 8,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      color: over ? AppColors.expense : color,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isPrivate ? 'Limite R\$ •••••' : 'Limite ${Formatters.money(limit)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}% usado',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: over ? AppColors.expense : color,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _BudgetProgressSection extends ConsumerWidget {
  const _BudgetProgressSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final all = ref.watch(categorySpendProvider);
    final theme = Theme.of(context);

    final spends = all.where((s) => s.hasLimit || s.spent > 0).toList()
      ..sort((a, b) => b.spent.compareTo(a.spent));
    if (spends.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.donut_large_rounded,
                size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Orçamentos por categoria',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final s in spends)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _BudgetTile(spend: s),
          ),
      ],
    );
  }
}

class _BudgetTile extends ConsumerWidget {
  const _BudgetTile({required this.spend});
  final CategorySpend spend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cat = spend.category;
    final color = Color(cat.colorValue);
    final isPrivate = ref.watch(privacyProvider);

    final pct = spend.hasLimit ? (spend.spent / spend.limit).clamp(0.0, 1.0) : 0.0;
    final over = spend.hasLimit && spend.spent > spend.limit;

    return AnimatedPressCard(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(CategoryIcons.resolve(cat.iconKey), color: color, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      cat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    child: isPrivate
                        ? Text(
                            'R\$ •••••',
                            key: ValueKey('hidden_budget_${cat.id}'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: over ? AppColors.expense : null,
                            ),
                          )
                        : AnimatedNumber(
                            key: ValueKey('visible_budget_${cat.id}'),
                            value: spend.spent,
                            formatter: Formatters.money,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: over ? AppColors.expense : null,
                            ),
                          ),
                  ),
                ],
              ),
              if (spend.hasLimit) ...[
                const SizedBox(height: AppSpacing.md),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: pct),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: over ? AppColors.expense : color,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isPrivate
                          ? 'Limite R\$ •••••'
                          : 'Limite ${Formatters.money(spend.limit)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      '${(pct * 100).round()}% usado',
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: over ? AppColors.expense : color,
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
