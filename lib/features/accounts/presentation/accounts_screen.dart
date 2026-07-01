// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/account.dart';
import 'account_form_sheet.dart';
import 'accounts_controller.dart';
import 'accounts_providers.dart';

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accountsAsync = ref.watch(accountsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carteiras'),
        actions: [
          IconButton(
            tooltip: 'Nova conta',
            icon: const Icon(Icons.add),
            onPressed: () => showAccountFormSheet(context),
          ),
        ],
      ),
      body: accountsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: mapError(e).message,
          onRetry: () => ref.invalidate(accountsControllerProvider),
        ),
        data: (accounts) {
          if (accounts.isEmpty) {
            return EmptyView(
              icon: Icons.account_balance_wallet_outlined,
              message: 'Nenhuma conta ainda.\n'
                  'Crie contas, carteiras ou cartões para separar seu dinheiro.',
              action: FilledButton.icon(
                onPressed: () => showAccountFormSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Nova conta'),
              ),
            );
          }
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: MonthSwitcher(),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: accounts.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, i) => _AccountCard(account: accounts[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _AccountCard extends ConsumerWidget {
  const _AccountCard({required this.account});
  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final color = Color(account.colorValue);
    final movement = ref.watch(accountMonthProvider)[account.id];
    final income = movement?.income ?? 0;
    final expense = movement?.expense ?? 0;
    final invoice = account.isCard
        ? (ref.watch(cardInvoiceProvider).asData?.value[account.id] ?? 0)
        : 0.0;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showAccountFormSheet(context, existing: account),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(account.type.icon, color: color),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(account.name,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        Text(account.type.label,
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (account.isCard)
                _CardInvoice(account: account, invoice: invoice)
              else
                _WalletMovement(income: income, expense: expense),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletMovement extends StatelessWidget {
  const _WalletMovement({required this.income, required this.expense});
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final net = income - expense;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            'Mês: +${Formatters.money(income)} / -${Formatters.money(expense)}',
            style: theme.textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Text(Formatters.money(net),
            style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: net >= 0 ? AppColors.income : AppColors.expense)),
      ],
    );
  }
}

class _CardInvoice extends StatelessWidget {
  const _CardInvoice({required this.account, required this.invoice});
  final Account account;
  final double invoice;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final limit = account.creditLimit ?? 0;
    final progress =
        limit <= 0 ? 0.0 : (invoice / limit).clamp(0.0, 1.0).toDouble();
    final over = limit > 0 && invoice > limit;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Fatura do mês', style: theme.textTheme.bodySmall),
            Text(Formatters.money(invoice),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
        if (limit > 0) ...[
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: over ? AppColors.expense : Color(account.colorValue),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'Limite ${Formatters.money(limit)}'
            '${account.closingDay != null ? ' · fecha dia ${account.closingDay}' : ''}'
            '${account.dueDay != null ? ' · vence dia ${account.dueDay}' : ''}',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}
