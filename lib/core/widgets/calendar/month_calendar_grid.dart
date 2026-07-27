// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../animations/animated_press_card.dart';

/// Presentational markers for a single day cell in [MonthCalendarGrid]: whether
/// the day has income, an expense, and/or something due. Domain-free so both the
/// personal and company calendars can feed it from their own ledgers.
@immutable
class DayMarkers {
  const DayMarkers({
    this.hasIncome = false,
    this.hasExpense = false,
    this.hasDue = false,
  });

  final bool hasIncome;
  final bool hasExpense;
  final bool hasDue;
}

/// The shared month calendar: weekday header + 7-column day grid + legend. It is
/// purely presentational — callers pass a `Map<int, DayMarkers>` keyed by
/// day-of-month, the currently selected day, and a tap callback. Used by the
/// personal [CalendarScreen] and the company calendar so the grid is built once.
class MonthCalendarGrid extends StatelessWidget {
  const MonthCalendarGrid({
    super.key,
    required this.month,
    required this.markers,
    required this.selectedDay,
    required this.onDaySelected,
  });

  /// Any date within the month being displayed.
  final DateTime month;

  /// Day-of-month (1-based) → markers. Days with no activity may be omitted.
  final Map<int, DayMarkers> markers;

  /// Day-of-month currently highlighted.
  final int selectedDay;

  /// Called with the tapped day's full [DateTime].
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    // Weekday in Dart: 1 (Mon) to 7 (Sun). We map Sun -> 0, Mon -> 1, etc.
    final firstWeekdayOffset = DateTime(month.year, month.month, 1).weekday % 7;
    final now = DateTime.now();

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Day of week headers.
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
        // Calendar grid.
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
              final isSelected = dayNumber == selectedDay;
              final marker = markers[dayNumber];
              final isToday = now.year == dayDate.year &&
                  now.month == dayDate.month &&
                  now.day == dayDate.day;

              return AnimatedPressCard(
                pressedScale: 0.88,
                borderRadius: BorderRadius.circular(AppRadii.sm),
                onTap: () => onDaySelected(dayDate),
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
        // Legend so the day-cell dots are readable without the tutorial.
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.sm, AppSpacing.md, 0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(
                  color: AppColors.income, label: l10n.calendarLegendIncome),
              const SizedBox(width: AppSpacing.md),
              _LegendItem(
                  color: AppColors.expense, label: l10n.calendarLegendExpense),
              const SizedBox(width: AppSpacing.md),
              _LegendItem(
                  color: Colors.orange, label: l10n.calendarLegendBills),
            ],
          ),
        ),
      ],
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
