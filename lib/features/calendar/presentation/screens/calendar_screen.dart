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
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/domain/category_icons.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/calendar/application/calendar_view_prefs.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/home/presentation/widgets/screen_tutorial.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';
import 'package:saldocerto/features/recurring/presentation/widgets/recurring_form_sheet.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> with ScreenTutorialHost<CalendarScreen> {
  DateTime? _selectedDate;

  final _kMonth = GlobalKey();
  final _kGrid = GlobalKey();
  final _kDay = GlobalKey();

  @override
  String get tourId => TourIds.calendar;

  @override
  String get tutorialScope => 'calendar';

  @override
  List<TutorialStep> tutorialSteps(AppLocalizations l10n) => [
    TutorialStep(key: _kMonth, title: l10n.tutorialCalendarMonthTitle, description: l10n.tutorialCalendarMonthDesc),
    TutorialStep(key: _kGrid, title: l10n.tutorialCalendarLegendTitle, description: l10n.tutorialCalendarLegendDesc),
    TutorialStep(key: _kDay, title: l10n.tutorialCalendarDayTitle, description: l10n.tutorialCalendarDayDesc),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final month = ref.watch(selectedMonthProvider);
    final txsAsync = ref.watch(transactionsControllerProvider);
    final billsAsync = ref.watch(recurringControllerProvider);
    final categories = ref.watch(categoriesControllerProvider).asData?.value ?? const <Category>[];
    final accounts = ref.watch(accountsControllerProvider).asData?.value ?? const <Account>[];

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    // Ensure _selectedDate matches current month if null or changed month
    if (_selectedDate == null || _selectedDate!.year != month.year || _selectedDate!.month != month.month) {
      final now = DateTime.now();
      if (now.year == month.year && now.month == month.month) {
        _selectedDate = DateTime(now.year, now.month, now.day);
      } else {
        _selectedDate = DateTime(month.year, month.month, 1);
      }
    }

    // Arm the spotlight once the month's data is loaded (the step targets are
    // only mounted then). Runs in this widget's own build — not inside the
    // AsyncValueView data closure — so `ref.watch` stays in the right scope.
    if (txsAsync.hasValue) maybeStartTutorial();

    // Collapse the month grid to give the day list the full height. Forced
    // open while the calendar tour should run, so its grid spotlight target
    // stays mounted (a returning user could have collapsed it before replaying).
    final tut = ref.watch(tutorialControllerProvider);
    final walkthroughActive = ref.watch(tutorialActiveProvider);
    final collapsed = ref.watch(calendarCollapsedProvider) && !tut.shouldAutoShow(tourId) && !walkthroughActive;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendarTitle),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: collapsed ? l10n.calendarExpand : l10n.calendarCollapse,
            icon: Icon(collapsed ? Icons.calendar_view_month_rounded : Icons.unfold_less_rounded),
            onPressed: () => ref.read(calendarCollapsedProvider.notifier).toggle(),
          ),
        ],
      ),
      body: AsyncValueView(
        value: txsAsync,
        onRetry: () => ref.invalidate(transactionsControllerProvider),
        data: (txs) {
          // Calendar "bills" are payables due — recurring income is excluded.
          final bills =
              billsAsync.asData?.value.where((b) => b.isExpense && b.isActiveInMonth(month)).toList() ??
              const <RecurringBill>[];

          final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
          // A bill due on the 31st still falls due on the last day of a shorter
          // month (Feb/April/…), so clamp its due day to the month length.
          int effectiveDueDay(RecurringBill b) => b.dueDay <= daysInMonth ? b.dueDay : daysInMonth;

          // Day-cell markers for the shared MonthCalendarGrid.
          final markers = <int, DayMarkers>{};
          for (var d = 1; d <= daysInMonth; d++) {
            final hasIncome = txs.any((t) => t.occurredOn.day == d && t.type == TxType.income);
            final hasExpense = txs.any((t) => t.occurredOn.day == d && t.type == TxType.expense);
            final hasBill = bills.any((b) => effectiveDueDay(b) == d);
            if (hasIncome || hasExpense || hasBill) {
              markers[d] = DayMarkers(hasIncome: hasIncome, hasExpense: hasExpense, hasDue: hasBill);
            }
          }

          final txsForDay = txs
              .where(
                (t) =>
                    t.occurredOn.year == _selectedDate!.year &&
                    t.occurredOn.month == _selectedDate!.month &&
                    t.occurredOn.day == _selectedDate!.day,
              )
              .toList();

          final billsForDay = bills.where((b) => effectiveDueDay(b) == _selectedDate!.day).toList();

          return Column(
            children: [
              tutorialTarget(
                tutorialSteps(l10n)[0],
                tutorialScope,
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                  child: MonthSwitcher(),
                ),
              ),
              const Divider(height: 1),
              // The month grid collapses (giving the day list the full height)
              // via the AppBar toggle; AnimatedSize slides it open/closed.
              AnimatedSize(
                duration: AppMotion.slow,
                curve: Curves.easeInOutCubic,
                alignment: Alignment.topCenter,
                child: collapsed
                    ? const SizedBox(width: double.infinity)
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          tutorialTarget(
                            tutorialSteps(l10n)[1],
                            tutorialScope,
                            MonthCalendarGrid(
                              month: month,
                              markers: markers,
                              selectedDay: _selectedDate!.day,
                              onDaySelected: (d) => setState(() => _selectedDate = d),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          const Divider(height: 1),
                        ],
                      ),
              ),
              // Day details header
              tutorialTarget(
                tutorialSteps(l10n)[2],
                tutorialScope,
                Padding(
                  padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Text(
                          l10n.calendarDayHeader(
                            _selectedDate!.day,
                            Formatters.monthYear(_selectedDate!).split(' ').first,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      // The summary ("3 lançamentos · 2 contas") is long in
                      // pt-BR; both sides shrink instead of overflowing.
                      Flexible(
                        child: Text(
                          l10n.calendarDaySummary(txsForDay.length, billsForDay.length),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.end,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Day details list
              Expanded(
                child: txsForDay.isEmpty && billsForDay.isEmpty
                    ? Center(
                        child: Text(
                          l10n.calendarNoActivity,
                          style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        children: [
                          if (billsForDay.isNotEmpty) ...[
                            Text(
                              l10n.calendarBillsDueSection,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: Colors.orange,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 6),
                            for (var i = 0; i < billsForDay.length; i++)
                              StaggeredItem(
                                index: i,
                                child: AnimatedPressCard(
                                  onTap: () => showRecurringFormSheet(context, existing: billsForDay[i]),
                                  borderRadius: BorderRadius.circular(AppRadii.md),
                                  child: Card(
                                    color: Colors.orange.withValues(alpha: 0.1),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                                    child: ListTile(
                                      leading: const Icon(Icons.event_repeat_rounded, color: Colors.orange),
                                      title: Text(
                                        billsForDay[i].name,
                                        style: const TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                      trailing: Text(
                                        Formatters.money(billsForDay[i].amount),
                                        style: const TextStyle(fontWeight: FontWeight.w800, color: Colors.orange),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            const SizedBox(height: AppSpacing.md),
                          ],
                          if (txsForDay.isNotEmpty) ...[
                            Text(
                              l10n.calendarTransactionsSection,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: scheme.primary,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            for (var i = 0; i < txsForDay.length; i++)
                              _TxDayTile(tx: txsForDay[i], index: i, categories: categories, accounts: accounts),
                          ],
                        ],
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TxDayTile extends StatelessWidget {
  const _TxDayTile({required this.tx, required this.index, required this.categories, required this.accounts});

  final Tx tx;
  final int index;
  final List<Category> categories;
  final List<Account> accounts;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isExpense = tx.type == TxType.expense;
    final category = categories.cast<Category?>().firstWhere((c) => c?.id == tx.categoryId, orElse: () => null);
    final account = accounts.cast<Account?>().firstWhere((a) => a?.id == tx.accountId, orElse: () => null);
    final color = category != null ? Color(category.colorValue) : (isExpense ? AppColors.expense : AppColors.income);

    return StaggeredItem(
      index: index,
      child: AnimatedPressCard(
        onTap: () => showAddTransactionSheet(context, existing: tx),
        borderRadius: BorderRadius.circular(AppRadii.md),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
          child: ListTile(
            leading: Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(10)),
              child: Icon(
                category != null
                    ? CategoryIcons.resolve(category.iconKey)
                    : (isExpense ? Icons.south_west_rounded : Icons.north_east_rounded),
                color: color,
                size: 20,
              ),
            ),
            title: Text(
              tx.description.isEmpty ? (category?.name ?? l10n.calendarTransactionFallback) : tx.description,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: account != null ? Text(account.name) : null,
            trailing: Text(
              '${isExpense ? "- " : "+ "}${Formatters.money(tx.amount)}',
              style: TextStyle(fontWeight: FontWeight.w800, color: isExpense ? AppColors.expense : AppColors.income),
            ),
          ),
        ),
      ),
    );
  }
}
