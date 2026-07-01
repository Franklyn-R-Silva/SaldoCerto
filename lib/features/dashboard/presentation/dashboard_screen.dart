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
              const SizedBox(height: AppSpacing.md),
              const _BillsSection(),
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
      spent: ref.watch(totalSpentProvider),
    );
  }
}

class _BillsSection extends ConsumerWidget {
  const _BillsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(monthlyBillsTotalProvider);
    if (total <= 0) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.warning.withValues(alpha: 0.15),
          child: const Icon(Icons.event_repeat, color: AppColors.warning),
        ),
        title: const Text('Contas fixas do mês'),
        subtitle: const Text('Saída mensal prevista'),
        trailing: Text(
          Formatters.money(total),
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

class _BudgetProgressSection extends ConsumerWidget {
  const _BudgetProgressSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spends = ref
        .watch(categorySpendProvider)
        .where((s) => s.limit > 0)
        .toList()
      ..sort((a, b) => b.progress.compareTo(a.progress));

    if (spends.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);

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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(s.category.name),
                    Text(
                      '${Formatters.money(s.spent)} / ${Formatters.money(s.limit)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xs),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: s.progress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: s.overBudget
                        ? AppColors.expense
                        : Color(s.category.colorValue),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
