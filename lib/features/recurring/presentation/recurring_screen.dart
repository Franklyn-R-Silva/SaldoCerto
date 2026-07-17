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
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/list_skeleton.dart';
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
    final incomeTotal = ref.watch(monthlyIncomeTotalProvider);
    final lookup = ref.watch(categoryLookupProvider);

    return AsyncValueView(
      value: billsAsync,
      onRetry: () => ref.invalidate(recurringControllerProvider),
      loading: const ListSkeleton(showHeader: true),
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
        // Predictable reading order: active bills first (paused ones sink to
        // the bottom, where their dimmed tiles already read as secondary), then
        // by due day ascending — the order you scan a bills list.
        final ordered = [...bills]..sort((a, b) {
          if (a.active != b.active) return a.active ? -1 : 1;
          return a.dueDay.compareTo(b.dueDay);
        });
        return Column(
          children: [
            StaggeredItem(
              index: 0,
              child: _TotalHeader(total: total, income: incomeTotal),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: ordered.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) {
                  final bill = ordered[i];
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
  const _TotalHeader({required this.total, required this.income});
  final double total;
  final double income;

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
      child: Column(
        children: [
          Row(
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
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(l10n.recurringFixedCommitments,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              )),
                          const SizedBox(width: 4),
                          InfoHint(
                            title: l10n.infoRecurringFixedTitle,
                            message: l10n.infoRecurringFixedBody,
                            size: 15,
                          ),
                        ],
                      ),
                      Text(l10n.recurringMonthlyActiveTotal,
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)),
                    ],
                  ),
                ],
              ),
              _HeaderAmount(
                value: total,
                color: AppColors.expense,
                masked: isPrivate,
                valueKey: 'total',
              ),
            ],
          ),
          if (income > 0) ...[
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.income.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.savings_outlined,
                          color: AppColors.income, size: 20),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Text(l10n.recurringMonthlyIncomeTotal,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        )),
                    const SizedBox(width: 4),
                    InfoHint(
                      title: l10n.infoRecurringIncomeTitle,
                      message: l10n.infoRecurringIncomeBody,
                      size: 15,
                    ),
                  ],
                ),
                _HeaderAmount(
                  value: income,
                  color: AppColors.income,
                  masked: isPrivate,
                  valueKey: 'income',
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _HeaderAmount extends StatelessWidget {
  const _HeaderAmount({
    required this.value,
    required this.color,
    required this.masked,
    required this.valueKey,
  });
  final double value;
  final Color color;
  final bool masked;
  final String valueKey;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w800,
          color: color,
        );
    return AnimatedSwitcher(
      duration: AppMotion.base,
      child: masked
          ? Text(Formatters.masked(), key: ValueKey('hidden_$valueKey'), style: style)
          : AnimatedNumber(
              key: ValueKey('visible_$valueKey'),
              value: value,
              formatter: Formatters.money,
              style: style,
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
    final amountColor = paused
        ? theme.colorScheme.onSurfaceVariant
        : (bill.isIncome ? AppColors.income : null);

    return AnimatedPressCard(
      onTap: () => showRecurringFormSheet(context, existing: bill),
      borderRadius: BorderRadius.circular(AppRadii.lg),
      child: Opacity(
        opacity: paused ? 0.6 : 1.0,
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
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
                    borderRadius: BorderRadius.circular(AppRadii.sm),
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
                  duration: AppMotion.base,
                  child: isPrivate
                      ? Text(Formatters.masked(),
                          key: ValueKey('hidden_bill_${bill.id}'),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: amountColor,
                          ))
                      : AnimatedNumber(
                          key: ValueKey('visible_bill_${bill.id}'),
                          value: bill.amount,
                          formatter: Formatters.money,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                            color: amountColor,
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
    final due = bill.isIncome
        ? l10n.recurringReceiveOnDay(bill.dueDay)
        : l10n.recurringDueOnDay(bill.dueDay);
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
