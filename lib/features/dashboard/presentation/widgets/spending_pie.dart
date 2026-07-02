// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/animations/animated_number.dart';
import '../../../../core/widgets/animations/animated_press_card.dart';
import '../dashboard_providers.dart';

/// One slice's worth of chart data.
class _Slice {
  const _Slice(this.label, this.value, this.color);
  final String label;
  final double value;
  final Color color;
}

/// Expenses-by-category donut chart with a legend. Hidden when nothing spent.
class SpendingPie extends ConsumerStatefulWidget {
  const SpendingPie({super.key});

  @override
  ConsumerState<SpendingPie> createState() => _SpendingPieState();
}

class _SpendingPieState extends ConsumerState<SpendingPie> {
  int _touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categorySpends = ref.watch(categorySpendProvider);
    final byCategory = ref.watch(spentByCategoryProvider);

    final slices = <_Slice>[
      for (final s in categorySpends)
        if (s.spent > 0)
          _Slice(s.category.name, s.spent, Color(s.category.colorValue)),
      if ((byCategory[null] ?? 0) > 0)
        _Slice('Sem categoria', byCategory[null]!, theme.colorScheme.outline),
    ]..sort((a, b) => b.value.compareTo(a.value));

    final total = slices.fold<double>(0, (sum, s) => sum + s.value);

    return AnimatedPressCard(
      pressedScale: 0.99,
      borderRadius: const BorderRadius.all(Radius.circular(20)),
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.pie_chart_rounded,
                    color: theme.colorScheme.primary,
                    size: 22,
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(
                    'Gastos por categoria',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              if (slices.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: AppSpacing.xl),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.donut_large_outlined,
                          size: 42,
                          color: theme.colorScheme.outlineVariant,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          'Nenhum gasto registrado neste mês.',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    // The donut is decorative for screen readers; expose a
                    // textual breakdown instead so the data isn't color-only.
                    Semantics(
                      label: 'Gráfico de gastos por categoria. '
                          '${[
                        for (final s in slices)
                          '${s.label}: '
                              '${total == 0 ? 0 : (s.value / total * 100).round()}%',
                      ].join(', ')}',
                      excludeSemantics: true,
                      child: SizedBox(
                        height: 170,
                        width: 170,
                        child: PieChart(
                        PieChartData(
                          pieTouchData: PieTouchData(
                            touchCallback:
                                (FlTouchEvent event, pieTouchResponse) {
                              setState(() {
                                if (!event.isInterestedForInteractions ||
                                    pieTouchResponse == null ||
                                    pieTouchResponse.touchedSection == null) {
                                  _touchedIndex = -1;
                                  return;
                                }
                                _touchedIndex = pieTouchResponse
                                    .touchedSection!.touchedSectionIndex;
                              });
                            },
                          ),
                          sectionsSpace: 3,
                          centerSpaceRadius: 42,
                          sections: [
                            for (int i = 0; i < slices.length; i++)
                              PieChartSectionData(
                                value: slices[i].value,
                                color: slices[i].color,
                                radius: _touchedIndex == i ? 32 : 26,
                                showTitle: false,
                              ),
                          ],
                        ),
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeOutCubic,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (int i = 0; i < slices.length; i++)
                            _LegendRow(
                              slice: slices[i],
                              percent: total == 0 ? 0 : slices[i].value / total,
                              isHighlighted: _touchedIndex == i,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.slice,
    required this.percent,
    required this.isHighlighted,
  });

  final _Slice slice;
  final double percent;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 6),
      decoration: BoxDecoration(
        color: isHighlighted
            ? slice.color.withValues(alpha: 0.12)
            : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isHighlighted ? 14 : 10,
            height: isHighlighted ? 14 : 10,
            decoration: BoxDecoration(
              color: slice.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              slice.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: isHighlighted ? FontWeight.w700 : FontWeight.normal,
                color: isHighlighted
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          AnimatedNumber(
            value: percent * 100,
            formatter: (v) => '${v.round()}%',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: isHighlighted
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}
