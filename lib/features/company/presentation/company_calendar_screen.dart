// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../transactions/presentation/transactions_controller.dart'
    show selectedMonthProvider;
import '../domain/company_calendar.dart';
import '../domain/company_recurring_bill.dart';
import '../domain/company_tx.dart';
import 'company_month_bar.dart';
import 'company_providers.dart';
import 'company_recurring_controller.dart';
import 'company_shell.dart' show paymentMethodLabel, showCompanyEntrySheet;

/// The company financial calendar — the same grid + day-list layout as the
/// personal [CalendarScreen], but reading the active company's ledger: settled
/// entries by day, pending payables/receivables by due date, and recurring bills
/// by due day. Rendered as a bare tab body inside the [CompanyShell] Scaffold.
class CompanyCalendarScreen extends ConsumerStatefulWidget {
  const CompanyCalendarScreen({super.key});

  @override
  ConsumerState<CompanyCalendarScreen> createState() =>
      _CompanyCalendarScreenState();
}

class _CompanyCalendarScreenState extends ConsumerState<CompanyCalendarScreen> {
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final month = ref.watch(selectedMonthProvider);
    final txsAsync = ref.watch(companyTransactionsControllerProvider);
    final bills = ref.watch(companyRecurringControllerProvider).asData?.value ??
        const <CompanyRecurringBill>[];

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Keep the selected day inside the visible month (mirrors the personal
    // calendar): today when viewing the current month, else the 1st.
    if (_selectedDate == null ||
        _selectedDate!.year != month.year ||
        _selectedDate!.month != month.month) {
      final now = DateTime.now();
      _selectedDate = (now.year == month.year && now.month == month.month)
          ? DateTime(now.year, now.month, now.day)
          : DateTime(month.year, month.month, 1);
    }

    return AsyncValueView<List<CompanyTx>>(
      value: txsAsync,
      onRetry: () => ref.invalidate(companyTransactionsControllerProvider),
      data: (txs) {
        final markers = buildCompanyCalendar(txs, bills, month);
        final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
        final firstWeekdayOffset =
            DateTime(month.year, month.month, 1).weekday % 7;
        int effectiveDueDay(CompanyRecurringBill b) =>
            b.dueDay <= daysInMonth ? b.dueDay : daysInMonth;

        final day = _selectedDate!;
        final settledForDay = [
          for (final t in txs)
            if (!t.isPending &&
                t.occurredOn.year == day.year &&
                t.occurredOn.month == day.month &&
                t.occurredOn.day == day.day)
              t,
        ];
        final dueForDay = [
          for (final t in txs)
            if (t.isPending &&
                t.dueDate != null &&
                t.dueDate!.year == day.year &&
                t.dueDate!.month == day.month &&
                t.dueDate!.day == day.day)
              t,
        ];
        final billsForDay = [
          for (final b in bills)
            if (b.active && effectiveDueDay(b) == day.day) b,
        ];

        return Column(
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: CompanyMonthBar(),
            ),
            const Divider(height: 1),
            // Weekday headers.
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _WeekDayLabel(l10n.calendarWeekdaySun),
                  _WeekDayLabel(l10n.calendarWeekdayMon),
                  _WeekDayLabel(l10n.calendarWeekdayTue),
                  _WeekDayLabel(l10n.calendarWeekdayWed),
                  _WeekDayLabel(l10n.calendarWeekdayThu),
                  _WeekDayLabel(l10n.calendarWeekdayFri),
                  _WeekDayLabel(l10n.calendarWeekdaySat),
                ],
              ),
            ),
            // Month grid.
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 7,
                  mainAxisSpacing: 6,
                  crossAxisSpacing: 6,
                  childAspectRatio: 1.0,
                ),
                itemCount: firstWeekdayOffset + daysInMonth,
                itemBuilder: (context, index) {
                  if (index < firstWeekdayOffset) {
                    return const SizedBox.shrink();
                  }
                  final dayNumber = index - firstWeekdayOffset + 1;
                  final dayDate = DateTime(month.year, month.month, dayNumber);
                  final isSelected = dayNumber == _selectedDate!.day;
                  final marker = markers[dayNumber];
                  final now = DateTime.now();
                  final isToday = now.year == dayDate.year &&
                      now.month == dayDate.month &&
                      now.day == dayDate.day;

                  return AnimatedPressCard(
                    pressedScale: 0.88,
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                    onTap: () => setState(() => _selectedDate = dayDate),
                    child: AnimatedContainer(
                      duration: AppMotion.base,
                      decoration: BoxDecoration(
                        color: isSelected
                            ? scheme.primary
                            : (isToday
                                ? scheme.primary.withValues(alpha: 0.12)
                                : scheme.surfaceContainerLow),
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        border: isToday && !isSelected
                            ? Border.all(color: scheme.primary, width: 1.5)
                            : null,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '$dayNumber',
                            style: TextStyle(
                              fontWeight: isSelected || isToday
                                  ? FontWeight.w800
                                  : FontWeight.w600,
                              color: isSelected
                                  ? scheme.onPrimary
                                  : scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              if (marker?.hasIncome ?? false)
                                _Dot(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.income),
                              if (marker?.hasExpense ?? false)
                                _Dot(
                                    color: isSelected
                                        ? Colors.white
                                        : AppColors.expense),
                              if (marker?.hasDue ?? false)
                                _Dot(
                                    color: isSelected
                                        ? Colors.amberAccent
                                        : Colors.orange),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            // Legend.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _LegendItem(
                      color: AppColors.income,
                      label: l10n.calendarLegendIncome),
                  const SizedBox(width: AppSpacing.md),
                  _LegendItem(
                      color: AppColors.expense,
                      label: l10n.calendarLegendExpense),
                  const SizedBox(width: AppSpacing.md),
                  _LegendItem(
                      color: Colors.orange, label: l10n.calendarLegendBills),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            // Day header.
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    l10n.calendarDayHeader(
                      day.day,
                      Formatters.monthYear(day).split(' ').first,
                    ),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    l10n.calendarDaySummary(settledForDay.length,
                        dueForDay.length + billsForDay.length),
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
            // Day details.
            Expanded(
              child: (settledForDay.isEmpty &&
                      dueForDay.isEmpty &&
                      billsForDay.isEmpty)
                  ? Center(
                      child: Text(
                        l10n.calendarNoActivity,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        if (dueForDay.isNotEmpty || billsForDay.isNotEmpty) ...[
                          Text(
                            l10n.calendarBillsDueSection,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: Colors.orange,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          for (var i = 0; i < dueForDay.length; i++)
                            _CompanyTxTile(tx: dueForDay[i], index: i),
                          for (var i = 0; i < billsForDay.length; i++)
                            StaggeredItem(
                              index: dueForDay.length + i,
                              child: Card(
                                color: Colors.orange.withValues(alpha: 0.1),
                                shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(AppRadii.md)),
                                child: ListTile(
                                  leading: const Icon(
                                      Icons.event_repeat_rounded,
                                      color: Colors.orange),
                                  title: Text(billsForDay[i].name,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  trailing: Text(
                                    Formatters.money(billsForDay[i].amount),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: Colors.orange),
                                  ),
                                ),
                              ),
                            ),
                          const SizedBox(height: AppSpacing.md),
                        ],
                        if (settledForDay.isNotEmpty) ...[
                          Text(
                            l10n.calendarTransactionsSection,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: scheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          for (var i = 0; i < settledForDay.length; i++)
                            _CompanyTxTile(tx: settledForDay[i], index: i),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// A single company entry row in the day list. Tapping opens the entry sheet so
/// the user can edit it, reusing the same form as the Entries tab.
class _CompanyTxTile extends StatelessWidget {
  const _CompanyTxTile({required this.tx, required this.index});

  final CompanyTx tx;
  final int index;

  @override
  Widget build(BuildContext context) {
    final color = tx.isIncome ? AppColors.income : AppColors.expense;
    final method = tx.paymentMethod;
    return StaggeredItem(
      index: index,
      child: AnimatedPressCard(
        onTap: () => showCompanyEntrySheet(context, existing: tx),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Card(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.md)),
          child: ListTile(
            leading: Icon(
                tx.isIncome
                    ? Icons.south_west_rounded
                    : Icons.north_east_rounded,
                color: color),
            title: Text(tx.description.isEmpty ? '—' : tx.description,
                style: const TextStyle(fontWeight: FontWeight.w700)),
            subtitle:
                method != null ? Text(paymentMethodLabel(method)) : null,
            trailing: Text(
              '${tx.isExpense ? "- " : "+ "}${Formatters.money(tx.amount)}',
              style: TextStyle(fontWeight: FontWeight.w800, color: color),
            ),
          ),
        ),
      ),
    );
  }
}

class _WeekDayLabel extends StatelessWidget {
  const _WeekDayLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 5,
      height: 5,
      margin: const EdgeInsets.symmetric(horizontal: 1.5),
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
