import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../../../core/version/app_version.dart';
import '../../auth/presentation/auth_controller.dart';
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
      appBar: AppBar(
        title: Text(firstName.isEmpty ? 'Olá' : 'Olá, $firstName'),
        actions: [
          IconButton(
            tooltip: 'Sair',
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(profileProvider);
          ref.invalidate(categoriesControllerProvider);
          ref.invalidate(recurringControllerProvider);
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
