// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../domain/recurring_bill.dart';
import 'recurring_controller.dart';
import 'recurring_form_sheet.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final billsAsync = ref.watch(recurringControllerProvider);
    final total = ref.watch(monthlyBillsTotalProvider);
    final lookup = ref.watch(categoryLookupProvider);

    return AsyncValueView(
      value: billsAsync,
      onRetry: () => ref.invalidate(recurringControllerProvider),
      data: (bills) {
        if (bills.isEmpty) {
          return EmptyView(
            icon: Icons.event_repeat_rounded,
            message: l10n.recurringEmptyMessage,
            action: FilledButton.icon(
              onPressed: () => showRecurringFormSheet(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.recurringNewBill),
            ),
          );
        }
        return Column(
          children: [
            StaggeredItem(
              index: 0,
              child: _TotalHeader(total: total),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: bills.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) {
                  final bill = bills[i];
                  return StaggeredItem(
                    index: i + 1,
                    child: _BillTile(
                      bill: bill,
                      iconKey: bill.categoryId == null
                          ? 'bills'
                          : lookup[bill.categoryId]?.iconKey ?? 'bills',
                      color: bill.categoryId == null
                          ? null
                          : lookup[bill.categoryId]?.colorValue,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TotalHeader extends ConsumerWidget {
  const _TotalHeader({required this.total});
  final double total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isPrivate = ref.watch(privacyProvider);
    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.expense.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.event_repeat_rounded,
                    color: AppColors.expense, size: 20),
              ),
              const SizedBox(width: AppSpacing.md),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.recurringFixedCommitments,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      )),
                  Text(l10n.recurringMonthlyActiveTotal,
                      style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant)),
                ],
              ),
            ],
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: isPrivate
                ? Text(Formatters.masked(),
                    key: const ValueKey('hidden_total'),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.expense,
                    ))
                : AnimatedNumber(
                    key: const ValueKey('visible_total'),
                    value: total,
                    formatter: Formatters.money,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: AppColors.expense,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _BillTile extends ConsumerWidget {
  const _BillTile({
    required this.bill,
    required this.iconKey,
    required this.color,
  });

  final RecurringBill bill;
  final String iconKey;
  final int? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isPrivate = ref.watch(privacyProvider);
    final tint = color != null ? Color(color!) : theme.colorScheme.primary;
    final now = DateTime.now();
    final month = DateTime(now.year, now.month, 1);
    final paused = !bill.active;

    return AnimatedPressCard(
      onTap: () => showRecurringFormSheet(context, existing: bill),
      borderRadius: BorderRadius.circular(16),
      child: Opacity(
        opacity: paused ? 0.6 : 1.0,
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: tint.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(CategoryIcons.resolve(iconKey),
                      color: tint, size: 22),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              bill.name,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (paused)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                l10n.recurringPausedBadge,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 9,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _status(l10n, month),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isPrivate
                      ? Text(Formatters.masked(),
                          key: ValueKey('hidden_bill_${bill.id}'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: paused ? theme.colorScheme.onSurfaceVariant : null,
                          ))
                      : AnimatedNumber(
                          key: ValueKey('visible_bill_${bill.id}'),
                          value: bill.amount,
                          formatter: Formatters.money,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: paused ? theme.colorScheme.onSurfaceVariant : null,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _status(AppLocalizations l10n, DateTime month) {
    final due = l10n.recurringDueOnDay(bill.dueDay);
    if (!bill.active) {
      return bill.isPeriod
          ? l10n.recurringStatusPausedPeriod
          : l10n.recurringStatusPausedPermanent;
    }
    if (!bill.isPeriod) return l10n.recurringStatusPermanent(due);

    final parcel = bill.installmentNumberFor(month);
    if (parcel != null) {
      return l10n.recurringStatusInstallment(parcel, bill.totalMonths!, due);
    }

    final start = bill.startMonth;
    if (start != null &&
        DateTime(month.year, month.month)
            .isBefore(DateTime(start.year, start.month))) {
      return l10n.recurringStatusStartsIn(Formatters.monthYear(start));
    }
    final end = bill.endMonth;
    return end != null
        ? l10n.recurringStatusEndedIn(Formatters.monthYear(end))
        : l10n.recurringStatusPeriod(due);
  }
}
