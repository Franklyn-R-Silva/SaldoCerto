// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/animations/animated_press_card.dart';
import '../../../../core/widgets/info_hint.dart';
import '../../../reports/presentation/reports_providers.dart';

/// The dashboard's 6-month income-vs-expense trend, as grouped bars. Sibling of
/// [SpendingPie] inside the charts carousel. Reuses [monthlyTotalsProvider] so
/// it stays in sync with the Reports screen.
class TrendBarChart extends ConsumerWidget {
  const TrendBarChart({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final totalsAsync = ref.watch(monthlyTotalsProvider);

    return AnimatedPressCard(
      pressedScale: 0.99,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xl)),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.bar_chart_rounded,
                      color: theme.colorScheme.primary, size: 22),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    l10n.dashboardTrendTitle,
                    style: theme.textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 6),
                  InfoHint(
                    title: l10n.infoTrendTitle,
                    message: l10n.infoTrendBody,
                    size: 16,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              totalsAsync.when(
                loading: () => const SizedBox(
                    height: 200,
                    child: Center(child: CircularProgressIndicator())),
                error: (_, _) => _empty(context, l10n),
                data: (totals) {
                  final hasData =
                      totals.any((t) => t.spent > 0 || t.income > 0);
                  if (!hasData) return _empty(context, l10n);
                  return _Chart(totals: totals);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _empty(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return SizedBox(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bar_chart_rounded,
                size: 42, color: theme.colorScheme.outlineVariant),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.dashboardNoSpending,
              style: theme.textTheme.bodyMedium
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chart extends StatelessWidget {
  const _Chart({required this.totals});
  final List<MonthTotal> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final maxValue = totals.fold<double>(
        0, (m, t) => [m, t.spent, t.income].reduce((a, b) => a > b ? a : b));
    final maxY = maxValue <= 0 ? 100.0 : maxValue * 1.25;

    return Semantics(
      // Decorative for screen readers; the textual summary carries the data.
      label: l10n.reportsTrendSemantics([
        for (final t in totals)
          '${Formatters.monthShort(t.month)}: '
              '${l10n.dashboardExpensesLabel} ${Formatters.money(t.spent)}, '
              '${l10n.dashboardIncomeLabel} ${Formatters.money(t.income)}',
      ].join('; ')),
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox(
            height: 190,
            child: BarChart(
              BarChartData(
                maxY: maxY,
                borderData: FlBorderData(show: false),
                gridData: const FlGridData(show: false),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final i = value.toInt();
                        if (i < 0 || i >= totals.length) {
                          return const SizedBox.shrink();
                        }
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            Formatters.monthShort(totals[i].month),
                            style: theme.textTheme.bodySmall
                                ?.copyWith(fontWeight: FontWeight.w600),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                barGroups: [
                  for (var i = 0; i < totals.length; i++)
                    BarChartGroupData(x: i, barsSpace: 4, barRods: [
                      BarChartRodData(
                        toY: totals[i].spent,
                        color: AppColors.expense,
                        width: 9,
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(5)),
                      ),
                      BarChartRodData(
                        toY: totals[i].income,
                        color: AppColors.income,
                        width: 9,
                        borderRadius:
                            const BorderRadius.vertical(top: Radius.circular(5)),
                      ),
                    ]),
                ],
              ),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendDot(
                  color: AppColors.expense, label: l10n.dashboardExpensesLabel),
              const SizedBox(width: AppSpacing.md),
              _LegendDot(
                  color: AppColors.income, label: l10n.dashboardIncomeLabel),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});
  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
