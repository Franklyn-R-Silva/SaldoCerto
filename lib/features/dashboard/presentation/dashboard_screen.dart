// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/account_form_sheet.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../accounts/presentation/accounts_providers.dart';
import '../../budget/presentation/categories_controller.dart';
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
            const StaggeredItem(index: 2, child: _PeriodSpending()),
            const StaggeredItem(index: 3, child: _CardsSection()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 4, child: SpendingPie()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 5, child: _BudgetProgressSection()),
          ],
        ],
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

class _PeriodCard extends StatelessWidget {
  const _PeriodCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final double value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
              AnimatedNumber(
                value: value,
                formatter: Formatters.money,
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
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

class _CardTile extends StatelessWidget {
  const _CardTile({required this.card, required this.invoice});
  final Account card;
  final double invoice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(card.colorValue);
    final limit = card.creditLimit ?? 0;
    final progress =
        limit <= 0 ? 0.0 : (invoice / limit).clamp(0.0, 1.0).toDouble();
    final over = limit > 0 && invoice > limit;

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
                      AnimatedNumber(
                        value: invoice,
                        formatter: Formatters.money,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: over ? AppColors.expense : null,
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
                    Text('Limite ${Formatters.money(limit)}',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        )),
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
      ..sort((a, b) {
        if (a.hasLimit != b.hasLimit) return a.hasLimit ? -1 : 1;
        return b.progress.compareTo(a.progress);
      });

    if (spends.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.pie_chart_outline_rounded,
                size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'Orçamento por categoria',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final s in spends)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: _CategoryProgress(spend: s),
          ),
      ],
    );
  }
}

class _CategoryProgress extends StatelessWidget {
  const _CategoryProgress({required this.spend});
  final CategorySpend spend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = Color(spend.category.colorValue);
    final progress = spend.hasLimit ? spend.progress.clamp(0.0, 1.0).toDouble() : 0.0;

    return AnimatedPressCard(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(Icons.category_rounded, size: 14, color: color),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        spend.category.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      AnimatedNumber(
                        value: spend.spent,
                        formatter: Formatters.money,
                        style: theme.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: spend.overBudget
                              ? AppColors.expense
                              : theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        spend.hasLimit
                            ? ' / ${Formatters.money(spend.limit)}'
                            : ' · sem limite',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                builder: (context, val, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: spend.overBudget ? AppColors.expense : color,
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
