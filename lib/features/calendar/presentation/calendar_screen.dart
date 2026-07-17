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
import '../../../core/widgets/month_switcher.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../home/presentation/screen_tutorial.dart';
import '../../home/presentation/tutorial_provider.dart';
import '../../recurring/domain/recurring_bill.dart';
import '../../recurring/presentation/recurring_controller.dart';
import '../../recurring/presentation/recurring_form_sheet.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/add_transaction_sheet.dart';
import '../../transactions/presentation/transactions_controller.dart';
import 'calendar_view_prefs.dart';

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
    final collapsed = ref.watch(calendarCollapsedProvider) &&
        !tut.shouldAutoShow(tourId) &&
        !walkthroughActive;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.calendarTitle),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: collapsed ? l10n.calendarExpand : l10n.calendarCollapse,
            icon: Icon(collapsed
                ? Icons.calendar_view_month_rounded
                : Icons.unfold_less_rounded),
            onPressed: () =>
                ref.read(calendarCollapsedProvider.notifier).toggle(),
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

          final firstDayOfMonth = DateTime(month.year, month.month, 1);
          final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
          // A bill due on the 31st still falls due on the last day of a shorter
          // month (Feb/April/…), so clamp its due day to the month length.
          int effectiveDueDay(RecurringBill b) =>
              b.dueDay <= daysInMonth ? b.dueDay : daysInMonth;
          // Weekday in Dart: 1 (Mon) to 7 (Sun). We map Sun -> 0, Mon -> 1, etc.
          final firstWeekdayOffset = firstDayOfMonth.weekday % 7;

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
                    : Column(mainAxisSize: MainAxisSize.min, children: [
              // Day of week headers
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: 10),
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
              // Calendar Grid
              tutorialTarget(
                tutorialSteps(l10n)[1],
                tutorialScope,
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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
                      final isSelected = dayDate.day == _selectedDate!.day;

                      final hasIncome = txs.any((t) => t.occurredOn.day == dayNumber && t.type == TxType.income);
                      final hasExpense = txs.any((t) => t.occurredOn.day == dayNumber && t.type == TxType.expense);
                      final hasBill = bills.any((b) => effectiveDueDay(b) == dayNumber);

                      final isToday =
                          DateTime.now().year == dayDate.year &&
                          DateTime.now().month == dayDate.month &&
                          DateTime.now().day == dayDate.day;

                      return AnimatedPressCard(
                        pressedScale: 0.88,
                        borderRadius: BorderRadius.circular(AppRadii.sm),
                        onTap: () => setState(() => _selectedDate = dayDate),
                        child: AnimatedContainer(
                          duration: AppMotion.base,
                          decoration: BoxDecoration(
                            color: isSelected
                                ? scheme.primary
                                : (isToday ? scheme.primary.withValues(alpha: 0.12) : scheme.surfaceContainerLow),
                            borderRadius: BorderRadius.circular(AppRadii.sm),
                            border: isToday && !isSelected ? Border.all(color: scheme.primary, width: 1.5) : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$dayNumber',
                                style: TextStyle(
                                  fontWeight: isSelected || isToday ? FontWeight.w800 : FontWeight.w600,
                                  color: isSelected ? scheme.onPrimary : scheme.onSurface,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  if (hasIncome) _Dot(color: isSelected ? Colors.white : AppColors.income),
                                  if (hasExpense) _Dot(color: isSelected ? Colors.white : AppColors.expense),
                                  if (hasBill) _Dot(color: isSelected ? Colors.amberAccent : Colors.orange),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              // Legend so the day-cell dots are readable without the tutorial.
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
                    ]),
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
                      Text(
                        l10n.calendarDayHeader(
                          _selectedDate!.day,
                          Formatters.monthYear(_selectedDate!).split(' ').first,
                        ),
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        l10n.calendarDaySummary(txsForDay.length, billsForDay.length),
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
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

/// A dot + label pair for the calendar legend explaining the day-cell markers.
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
