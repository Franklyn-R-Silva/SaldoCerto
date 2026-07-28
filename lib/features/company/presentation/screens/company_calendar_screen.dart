// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/widgets/animations/animated_press_card.dart';
import 'package:saldocerto/core/widgets/animations/staggered_item.dart';
import 'package:saldocerto/core/widgets/async_value_view.dart';
import 'package:saldocerto/core/widgets/calendar/month_calendar_grid.dart';
import 'package:saldocerto/core/widgets/month_switcher.dart';
import 'package:saldocerto/features/company/application/company_providers.dart';
import 'package:saldocerto/features/company/application/company_recurring_controller.dart';
import 'package:saldocerto/features/company/domain/models/company_calendar.dart';
import 'package:saldocerto/features/company/domain/models/company_recurring_bill.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart' show selectedMonthProvider;
import 'package:saldocerto/l10n/app_localizations.dart';

import 'package:saldocerto/features/company/presentation/screens/company_shell.dart'
    show paymentMethodLabel, showCompanyEntrySheet;

/// The company financial calendar — the same grid + day-list layout as the
/// personal [CalendarScreen], but reading the active company's ledger: settled
/// entries by day, pending payables/receivables by due date, and recurring bills
/// by due day. Rendered as a bare tab body inside the [CompanyShell] Scaffold.
class CompanyCalendarScreen extends ConsumerStatefulWidget {
  const CompanyCalendarScreen({super.key});

  @override
  ConsumerState<CompanyCalendarScreen> createState() => _CompanyCalendarScreenState();
}

class _CompanyCalendarScreenState extends ConsumerState<CompanyCalendarScreen> {
  DateTime? _selectedDate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final month = ref.watch(selectedMonthProvider);
    final txsAsync = ref.watch(companyTransactionsControllerProvider);
    final bills = ref.watch(companyRecurringControllerProvider).asData?.value ?? const <CompanyRecurringBill>[];

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Keep the selected day inside the visible month (mirrors the personal
    // calendar): today when viewing the current month, else the 1st.
    if (_selectedDate == null || _selectedDate!.year != month.year || _selectedDate!.month != month.month) {
      final now = DateTime.now();
      _selectedDate = (now.year == month.year && now.month == month.month)
          ? DateTime(now.year, now.month, now.day)
          : DateTime(month.year, month.month, 1);
    }

    return AsyncValueView<List<CompanyTx>>(
      value: txsAsync,
      onRetry: () => ref.invalidate(companyTransactionsControllerProvider),
      data: (txs) {
        final calendar = buildCompanyCalendar(txs, bills, month);
        final markers = {
          for (final e in calendar.entries)
            e.key: DayMarkers(hasIncome: e.value.hasIncome, hasExpense: e.value.hasExpense, hasDue: e.value.hasDue),
        };
        final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
        int effectiveDueDay(CompanyRecurringBill b) => b.dueDay <= daysInMonth ? b.dueDay : daysInMonth;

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
              child: MonthSwitcher(),
            ),
            const Divider(height: 1),
            // Shared month grid (weekday header + day cells + legend).
            MonthCalendarGrid(
              month: month,
              markers: markers,
              selectedDay: _selectedDate!.day,
              onDaySelected: (d) => setState(() => _selectedDate = d),
            ),
            const SizedBox(height: AppSpacing.sm),
            const Divider(height: 1),
            // Day header.
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.calendarDayHeader(day.day, Formatters.monthYear(day).split(' ').first),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  // Mirrors the personal calendar: both sides shrink rather
                  // than overflow when the pt-BR summary runs long.
                  Flexible(
                    child: Text(
                      l10n.calendarDaySummary(settledForDay.length, dueForDay.length + billsForDay.length),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                  ),
                ],
              ),
            ),
            // Day details.
            Expanded(
              child: (settledForDay.isEmpty && dueForDay.isEmpty && billsForDay.isEmpty)
                  ? Center(
                      child: Text(
                        l10n.calendarNoActivity,
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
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
                          for (var i = 0; i < dueForDay.length; i++) _CompanyTxTile(tx: dueForDay[i], index: i),
                          for (var i = 0; i < billsForDay.length; i++)
                            StaggeredItem(
                              index: dueForDay.length + i,
                              child: Card(
                                color: Colors.orange.withValues(alpha: 0.1),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                                child: ListTile(
                                  leading: const Icon(Icons.event_repeat_rounded, color: Colors.orange),
                                  title: Text(billsForDay[i].name, style: const TextStyle(fontWeight: FontWeight.w700)),
                                  trailing: Text(
                                    Formatters.money(billsForDay[i].amount),
                                    style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.orange),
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
                          for (var i = 0; i < settledForDay.length; i++) _CompanyTxTile(tx: settledForDay[i], index: i),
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
          child: ListTile(
            leading: Icon(tx.isIncome ? Icons.south_west_rounded : Icons.north_east_rounded, color: color),
            title: Text(
              tx.description.isEmpty ? '—' : tx.description,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: method != null ? Text(paymentMethodLabel(method)) : null,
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
