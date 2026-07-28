// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/privacy/privacy_provider.dart';
import 'package:saldocerto/core/widgets/animations/animated_number.dart';
import 'package:saldocerto/core/widgets/animations/animated_press_card.dart';
import 'package:saldocerto/core/widgets/animations/staggered_item.dart';
import 'package:saldocerto/core/widgets/async_value_view.dart';
import 'package:saldocerto/core/widgets/list_skeleton.dart';
import 'package:saldocerto/core/widgets/month_switcher.dart';
import 'package:saldocerto/core/widgets/state_views.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/accounts/application/accounts_providers.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';
import 'package:saldocerto/features/accounts/presentation/widgets/account_form_sheet.dart';
import 'package:saldocerto/features/accounts/presentation/widgets/account_invoice_sheet.dart';
import 'package:saldocerto/features/transactions/presentation/widgets/transfer_sheet.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Localized label for an [AccountType].
String _accountTypeLabel(AppLocalizations l10n, AccountType type) => switch (type) {
  AccountType.checking => l10n.accountTypeChecking,
  AccountType.savings => l10n.accountTypeSavings,
  AccountType.cash => l10n.accountTypeCash,
  AccountType.creditCard => l10n.accountTypeCreditCard,
};

class AccountsScreen extends ConsumerWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final accountsAsync = ref.watch(accountsControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accountsTitle),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l10n.accountsTransferTooltip,
            icon: const Icon(Icons.sync_alt_rounded),
            onPressed: () => showTransferSheet(context),
          ),
          IconButton(
            tooltip: l10n.accountsNew,
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () => showAccountFormSheet(context),
          ),
        ],
      ),
      body: AsyncValueView(
        value: accountsAsync,
        onRetry: () => ref.invalidate(accountsControllerProvider),
        loading: const ListSkeleton(showHeader: true),
        data: (accounts) {
          if (accounts.isEmpty) {
            return EmptyView(
              icon: Icons.account_balance_wallet_outlined,
              message: l10n.accountsEmpty,
              action: FilledButton.icon(
                onPressed: () => showAccountFormSheet(context),
                icon: const Icon(Icons.add),
                label: Text(l10n.accountsNew),
              ),
            );
          }
          // Wallets first, cards last: wallets carry a real balance ("money you
          // have"), cards an invoice ("money you owe") — the same split the
          // total-balance header makes. Stable partition keeps intra-group order.
          final ordered = [...accounts.where((a) => !a.isCard), ...accounts.where((a) => a.isCard)];
          return Column(
            children: [
              const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                child: MonthSwitcher(),
              ),
              _TotalBalanceHeader(accounts: accounts),
              if (accounts.length > 1) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
                  child: AnimatedPressCard(
                    onTap: () => showTransferSheet(context),
                    borderRadius: BorderRadius.circular(AppRadii.md),
                    child: OutlinedButton.icon(
                      onPressed: () => showTransferSheet(context),
                      icon: const Icon(Icons.sync_alt_rounded),
                      label: Text(l10n.accountsTransferButton),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(44),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                      ),
                    ),
                  ),
                ),
              ],
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: ordered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, i) => StaggeredItem(
                    index: i,
                    child: _AccountCard(account: ordered[i]),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Header summing the all-time balance of every non-card account (wallets).
class _TotalBalanceHeader extends ConsumerWidget {
  const _TotalBalanceHeader({required this.accounts});
  final List<Account> accounts;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isPrivate = ref.watch(privacyProvider);
    final balances = ref.watch(accountBalancesProvider).asData?.value ?? {};
    // Only wallets have a "real balance"; cards are excluded (they show an
    // invoice, not a positive balance).
    final wallets = accounts.where((a) => !a.isCard);
    if (wallets.isEmpty) return const SizedBox.shrink();
    final total = wallets.fold<double>(0, (sum, a) => sum + (balances[a.id] ?? 0));

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 12),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(
              child: Text(
                l10n.accountsTotalBalance,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            isPrivate
                ? Text(
                    Formatters.masked(),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: total >= 0 ? AppColors.income : AppColors.expense,
                    ),
                  )
                : AnimatedNumber(
                    value: total,
                    formatter: Formatters.money,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: total >= 0 ? AppColors.income : AppColors.expense,
                    ),
                  ),
          ],
        ),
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
    final invoice = account.isCard ? (ref.watch(cardInvoiceProvider).asData?.value[account.id] ?? 0) : 0.0;

    return AnimatedPressCard(
      onTap: () =>
          account.isCard ? showInvoiceSheet(context, account) : showAccountFormSheet(context, existing: account),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(account.iconData, color: color, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // User-entered and free-form: ellipsize like every
                        // other tile instead of wrapping to several lines.
                        Text(
                          account.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _accountTypeLabel(AppLocalizations.of(context), account.type),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              if (account.isCard)
                _CardInvoice(account: account, invoice: invoice)
              else
                _WalletMovement(accountId: account.id, income: income, expense: expense),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletMovement extends ConsumerWidget {
  const _WalletMovement({required this.accountId, required this.income, required this.expense});
  final String accountId;
  final double income;
  final double expense;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isPrivate = ref.watch(privacyProvider);
    // All-time balance (opening + every income/expense). Falls back to the
    // month net while the balances query is loading.
    final net = income - expense;
    final balance = ref.watch(accountBalancesProvider).asData?.value[accountId] ?? net;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.accountsBalanceLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AnimatedSwitcher(
                duration: AppMotion.base,
                child: isPrivate
                    ? Text(
                        Formatters.masked(),
                        key: const ValueKey('hidden_wallet'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: balance >= 0 ? AppColors.income : AppColors.expense,
                        ),
                      )
                    : AnimatedNumber(
                        key: const ValueKey('visible_wallet'),
                        value: balance,
                        formatter: Formatters.money,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: balance >= 0 ? AppColors.income : AppColors.expense,
                        ),
                      ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            isPrivate
                ? l10n.accountsMonthMovement(Formatters.masked(), Formatters.masked())
                : l10n.accountsMonthMovement(Formatters.money(income), Formatters.money(expense)),
            style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _CardInvoice extends ConsumerWidget {
  const _CardInvoice({required this.account, required this.invoice});
  final Account account;
  final double invoice;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isPrivate = ref.watch(privacyProvider);
    final limit = account.creditLimit ?? 0;
    final progress = limit <= 0 ? 0.0 : (invoice / limit).clamp(0.0, 1.0).toDouble();
    final over = limit > 0 && invoice > limit;
    final color = Color(account.colorValue);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  l10n.accountsMonthInvoice,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AnimatedSwitcher(
                duration: AppMotion.base,
                child: isPrivate
                    ? Text(
                        Formatters.masked(),
                        key: const ValueKey('hidden_card'),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: over ? AppColors.expense : null,
                        ),
                      )
                    : AnimatedNumber(
                        key: const ValueKey('visible_card'),
                        value: invoice,
                        formatter: Formatters.money,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: over ? AppColors.expense : null,
                        ),
                      ),
              ),
            ],
          ),
          if (limit > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: progress),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, val, _) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: LinearProgressIndicator(
                  value: val,
                  minHeight: 8,
                  backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  color: over ? AppColors.expense : color,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.accountsLimit(Formatters.money(limit)),
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
          _CardCycleStatus(account: account),
        ],
      ),
    );
  }
}

/// A credit card's live cycle state: an "Aberta"/"Fechada" pill plus the most
/// relevant countdown (closes in N days while open, due in N days once closed)
/// and the other key day. Renders nothing when the card has no closing/due day.
class _CardCycleStatus extends StatelessWidget {
  const _CardCycleStatus({required this.account});
  final Account account;

  @override
  Widget build(BuildContext context) {
    final info = cardStatusNow(account, DateTime.now());
    if (info == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final open = info.status == CardStatus.open;
    final pillColor = open ? AppColors.income : AppColors.warning;
    final detail = open
        ? '${l10n.accountsCardClosesIn(info.daysToClose)} · ${l10n.accountsCardDueDay(account.dueDay!)}'
        : '${l10n.accountsCardDueIn(info.daysToDue)} · ${l10n.accountsCardClosingDay(account.closingDay!)}';
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: pillColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(
              open ? l10n.accountsCardOpen : l10n.accountsCardClosed,
              style: theme.textTheme.labelSmall?.copyWith(color: pillColor, fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              detail,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
