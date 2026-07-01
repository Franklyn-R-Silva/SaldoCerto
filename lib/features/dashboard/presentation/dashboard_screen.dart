// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/version/app_version.dart';
import '../../../core/widgets/app_drawer.dart';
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
    final profile = ref.watch(profileProvider).asData?.value;
    final txsAsync = ref.watch(transactionsControllerProvider);
    final firstName = (profile?.fullName ?? '').split(' ').first;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(firstName.isEmpty ? 'Olá' : 'Olá, $firstName'),
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(profileProvider);
          ref.invalidate(categoriesControllerProvider);
          ref.invalidate(recurringControllerProvider);
          ref.invalidate(accountsControllerProvider);
          ref.invalidate(transactionsControllerProvider);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
          children: [
            const MonthSwitcher(),
            const SizedBox(height: AppSpacing.sm),
            if (txsAsync.isLoading && !txsAsync.hasValue)
              const Padding(
                padding: EdgeInsets.only(top: AppSpacing.xl),
                child: LoadingView(),
              )
            else ...[
              const _BalanceSection(),
              const SizedBox(height: AppSpacing.md),
              const _PeriodSpending(),
              const _CardsSection(),
              const SizedBox(height: AppSpacing.lg),
              const SpendingPie(),
              const SizedBox(height: AppSpacing.lg),
              const _BudgetProgressSection(),
            ],
            const SizedBox(height: AppSpacing.lg),
            const _VersionFooter(),
          ],
        ),
      ),
    );
  }
}

class _VersionFooter extends ConsumerWidget {
  const _VersionFooter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final version = ref.watch(appVersionProvider).asData?.value ?? '';
    if (version.isEmpty) return const SizedBox.shrink();
    return Center(
      child: Text(
        'SaldoCerto $version',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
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
            icon: Icons.today_outlined,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _PeriodCard(
            label: 'Esta semana',
            value: week,
            icon: Icons.date_range_outlined,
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: theme.colorScheme.onSurfaceVariant),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(Formatters.money(value),
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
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
          Text('Cartões',
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w600)),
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

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showAccountFormSheet(context, existing: card),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.credit_card, color: color, size: 20),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(card.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ),
                  Text('Fatura ${Formatters.money(invoice)}',
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ],
              ),
              if (limit > 0) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: over ? AppColors.expense : color,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text('Limite ${Formatters.money(limit)}',
                    style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant)),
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

    // Show categories the user actually cares about this month: those with a
    // limit set, or with some spending. Limited ones first (highest use).
    final spends = all.where((s) => s.hasLimit || s.spent > 0).toList()
      ..sort((a, b) {
        if (a.hasLimit != b.hasLimit) return a.hasLimit ? -1 : 1;
        return b.progress.compareTo(a.progress);
      });

    if (spends.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Orçamento por categoria',
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600)),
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(spend.category.name),
            Text(
              spend.hasLimit
                  ? '${Formatters.money(spend.spent)} / ${Formatters.money(spend.limit)}'
                  : '${Formatters.money(spend.spent)} · sem limite',
              style: theme.textTheme.bodySmall?.copyWith(
                color: spend.overBudget
                    ? AppColors.expense
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.xs),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            // No limit → keep the bar empty as a subtle "set a limit" cue.
            value: spend.hasLimit ? spend.progress : 0,
            minHeight: 8,
            backgroundColor: theme.colorScheme.surfaceContainerHighest,
            color: spend.overBudget ? AppColors.expense : color,
          ),
        ),
      ],
    );
  }
}
