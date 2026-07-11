// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../../transactions/presentation/transfer_sheet.dart';
import '../domain/account.dart';
import 'account_form_sheet.dart';
import 'accounts_providers.dart';

/// Opens the credit-card invoice detail for the selected month's cycle:
/// total, closing/due dates, best purchase day, the cycle's transactions and a
/// "pay invoice" action.
Future<void> showInvoiceSheet(BuildContext context, Account card) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _InvoiceSheet(card: card),
  );
}

class _InvoiceSheet extends ConsumerWidget {
  const _InvoiceSheet({required this.card});
  final Account card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final month = ref.watch(selectedMonthProvider);
    final detailAsync = ref.watch(cardInvoiceDetailProvider(card.id));
    final isPrivate = ref.watch(privacyProvider);
    final lookup = ref.watch(categoryLookupProvider);
    final color = Color(card.colorValue);
    final limit = card.creditLimit ?? 0;

    return Padding(
      padding:
          const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg),
      child: ConstrainedBox(
        constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85),
        child: detailAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (e, _) => Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(localizeError(context, e),
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: AppColors.expense)),
          ),
          data: (inv) {
            final progress = limit <= 0
                ? 0.0
                : (inv.total / limit).clamp(0.0, 1.0).toDouble();
            final over = limit > 0 && inv.total > limit;

            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header: card name + cycle month.
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(Icons.credit_card_rounded, color: color),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(card.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          Text(l10n.cardInvoiceTitle(Formatters.monthYear(month)),
                              style: theme.textTheme.bodySmall
                                  ?.copyWith(color: scheme.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      tooltip: l10n.cardInvoiceEdit,
                      onPressed: () {
                        Navigator.of(context).pop();
                        showAccountFormSheet(context, existing: card);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                // Invoice total.
                Center(
                  child: isPrivate
                      ? Text(Formatters.masked(),
                          style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: over ? AppColors.expense : null))
                      : AnimatedNumber(
                          value: inv.total,
                          formatter: Formatters.money,
                          style: theme.textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: over ? AppColors.expense : null)),
                ),
                if (limit > 0) ...[
                  const SizedBox(height: AppSpacing.sm),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: over ? AppColors.expense : color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${l10n.dashboardLimit(isPrivate ? Formatters.masked() : Formatters.money(limit))} · ${l10n.dashboardPercentUsed((progress * 100).round())}',
                    style: theme.textTheme.labelSmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
                const SizedBox(height: AppSpacing.md),
                // Cycle info.
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: [
                    if (cardStatusNow(card, DateTime.now()) case final s?)
                      _InfoChip(
                        icon: s.status == CardStatus.open
                            ? Icons.lock_open_outlined
                            : Icons.lock_outline,
                        label: s.status == CardStatus.open
                            ? l10n.accountsCardOpen
                            : l10n.accountsCardClosed,
                      ),
                    _InfoChip(
                        icon: Icons.lock_clock_outlined,
                        label: l10n.cardInvoiceClosingOn(
                            Formatters.date(inv.cycle.thisClose))),
                    _InfoChip(
                        icon: Icons.event_outlined,
                        label: l10n.cardInvoiceDueOn(
                            Formatters.date(inv.cycle.dueDate))),
                    if (card.closingDay != null)
                      _InfoChip(
                          icon: Icons.savings_outlined,
                          label: l10n
                              .cardInvoiceBestDay(inv.cycle.bestPurchaseDay)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1),
                // Transactions in the cycle.
                Flexible(
                  child: inv.txs.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: Text(l10n.cardInvoiceEmpty,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant)),
                        )
                      : ListView.separated(
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(
                              vertical: AppSpacing.sm),
                          itemCount: inv.txs.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final t = inv.txs[i];
                            final cat = lookup[t.categoryId];
                            return Row(
                              children: [
                                Icon(
                                    cat != null
                                        ? CategoryIcons.resolve(cat.iconKey)
                                        : Icons.receipt_long_outlined,
                                    size: 20,
                                    color: cat != null
                                        ? Color(cat.colorValue)
                                        : scheme.onSurfaceVariant),
                                const SizedBox(width: AppSpacing.sm),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                          t.description.isEmpty
                                              ? (cat?.name ?? l10n.txNoCategory)
                                              : t.description,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: theme.textTheme.bodyMedium
                                              ?.copyWith(
                                                  fontWeight: FontWeight.w600)),
                                      Text(Formatters.date(t.occurredOn),
                                          style: theme.textTheme.labelSmall
                                              ?.copyWith(
                                                  color:
                                                      scheme.onSurfaceVariant)),
                                    ],
                                  ),
                                ),
                                Text(
                                    isPrivate
                                        ? Formatters.masked()
                                        : Formatters.money(t.amount),
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.expense)),
                              ],
                            );
                          },
                        ),
                ),
                const SizedBox(height: AppSpacing.md),
                FilledButton.icon(
                  onPressed: inv.total <= 0
                      ? null
                      : () {
                          Navigator.of(context).pop();
                          showTransferSheet(context, initialDestAccount: card);
                        },
                  icon: const Icon(Icons.payments_outlined),
                  label: Text(l10n.cardInvoicePay),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label,
              style: theme.textTheme.labelSmall
                  ?.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
