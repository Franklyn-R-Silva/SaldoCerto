// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/widgets/animations/animated_number.dart';
import '../../../../core/widgets/animations/animated_press_card.dart';
import '../../../../core/widgets/info_hint.dart';
import '../dashboard_providers.dart';
import '../dashboard_view_prefs.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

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
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final categorySpends = ref.watch(categorySpendProvider);
    final byCategory = ref.watch(spentByCategoryProvider);
    final billsByCategory = ref.watch(billsByCategoryProvider);
    final showLegend = ref.watch(pieShowLegendProvider);
    // Categorized slices use CategorySpend.spent (transactions + fixed bills), so
    // the uncategorized slice must also add uncategorized fixed bills — otherwise
    // the total and every percentage are computed off an inconsistent basis.
    final uncategorized =
        (byCategory[null] ?? 0) + (billsByCategory[null] ?? 0);

    final slices = <_Slice>[
      for (final s in categorySpends)
        if (s.spent > 0)
          _Slice(s.category.name, s.spent, Color(s.category.colorValue)),
      if (uncategorized > 0)
        _Slice(l10n.dashboardUncategorized, uncategorized,
            theme.colorScheme.outline),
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
                  Expanded(
                    child: Text(
                      l10n.dashboardSpendingByCategory,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  InfoHint(
                    title: l10n.infoSpendingByCategoryTitle,
                    message: l10n.infoSpendingByCategoryBody,
                    size: 16,
                  ),
                  if (slices.isNotEmpty)
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: l10n.dashboardToggleLegend,
                      icon: Icon(
                        Icons.legend_toggle_rounded,
                        color: showLegend
                            ? theme.colorScheme.primary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                      onPressed: () =>
                          ref.read(pieShowLegendProvider.notifier).toggle(),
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
                          l10n.dashboardNoSpending,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    // Em telas estreitas a legenda fica ilegível ao lado do
                    // donut; abaixo de 380px empilhamos (legenda embaixo).
                    final stacked = constraints.maxWidth < 380;

                    final donut = _Donut(
                      slices: slices,
                      total: total,
                      touchedIndex: _touchedIndex,
                      onTouch: (i) => setState(() => _touchedIndex = i),
                    );

                    // Legend hidden: just the donut (tap a slice for its detail),
                    // so the card stays compact and grows only when shown.
                    if (!showLegend) return Center(child: donut);

                    final legend = Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (int i = 0; i < slices.length; i++)
                          _LegendRow(
                            slice: slices[i],
                            percent:
                                total == 0 ? 0 : slices[i].value / total,
                            isHighlighted: _touchedIndex == i,
                          ),
                      ],
                    );

                    if (stacked) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Center(child: donut),
                          const SizedBox(height: AppSpacing.lg),
                          legend,
                        ],
                      );
                    }
                    return Row(
                      children: [
                        donut,
                        const SizedBox(width: AppSpacing.lg),
                        Expanded(child: legend),
                      ],
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Donut interativo: tocar numa fatia a seleciona (fixa), escurece as demais e
/// mostra categoria + valor + % no centro. Tocar de novo (ou fora) limpa.
class _Donut extends StatelessWidget {
  const _Donut({
    required this.slices,
    required this.total,
    required this.touchedIndex,
    required this.onTouch,
  });

  final List<_Slice> slices;
  final double total;
  final int touchedIndex;
  final ValueChanged<int> onTouch;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final selected = touchedIndex >= 0 && touchedIndex < slices.length
        ? slices[touchedIndex]
        : null;

    return Semantics(
      // O donut é decorativo para leitores de tela; expomos o detalhamento
      // textual para os dados não ficarem apenas em cores.
      label: l10n.dashboardChartSemantics([
        for (final s in slices)
          '${s.label}: ${total == 0 ? 0 : (s.value / total * 100).round()}%',
      ].join(', ')),
      excludeSemantics: true,
      child: SizedBox(
        height: 170,
        width: 170,
        child: Stack(
          alignment: Alignment.center,
          children: [
            PieChart(
              PieChartData(
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    // Só reage ao "soltar" o toque, para a seleção ser fixa.
                    if (event is! FlTapUpEvent &&
                        event is! FlLongPressEnd) {
                      return;
                    }
                    final idx =
                        response?.touchedSection?.touchedSectionIndex ?? -1;
                    onTouch(idx == touchedIndex ? -1 : idx);
                  },
                ),
                sectionsSpace: 3,
                centerSpaceRadius: 46,
                sections: [
                  for (int i = 0; i < slices.length; i++)
                    PieChartSectionData(
                      value: slices[i].value,
                      color: touchedIndex == -1 || touchedIndex == i
                          ? slices[i].color
                          : slices[i].color.withValues(alpha: 0.30),
                      radius: touchedIndex == i ? 34 : 26,
                      showTitle: false,
                    ),
                ],
              ),
              duration: const Duration(milliseconds: 350),
              curve: Curves.easeOutCubic,
            ),
            // Rótulo central (não intercepta o toque do gráfico).
            IgnorePointer(
              child: SizedBox(
                width: 84,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      selected?.label ?? l10n.dashboardTotal,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      Formatters.moneyCompact(selected?.value ?? total),
                      maxLines: 1,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: selected?.color ?? theme.colorScheme.onSurface,
                      ),
                    ),
                    if (selected != null && total > 0)
                      Text(
                        '${(selected.value / total * 100).round()}%',
                        style: theme.textTheme.labelSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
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
