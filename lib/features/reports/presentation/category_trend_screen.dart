// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import 'category_trend_providers.dart';
import 'reports_providers.dart';

/// "Tendência por categoria": the last-6-months spending line for one category,
/// with a picker to switch categories. Reached from the Reports screen.
class CategoryTrendScreen extends ConsumerStatefulWidget {
  const CategoryTrendScreen({super.key, this.initialCategoryId});

  /// Preselect a category (e.g. when opened from a category tap). Falls back to
  /// the first category when null or not found.
  final String? initialCategoryId;

  @override
  ConsumerState<CategoryTrendScreen> createState() =>
      _CategoryTrendScreenState();
}

class _CategoryTrendScreenState extends ConsumerState<CategoryTrendScreen> {
  String? _categoryId;

  @override
  void initState() {
    super.initState();
    _categoryId = widget.initialCategoryId;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesControllerProvider).asData?.value ??
        const <Category>[];

    // Keep the selection valid: default to the first category, and reset if the
    // selected one was deleted.
    if (categories.isNotEmpty &&
        (_categoryId == null ||
            !categories.any((c) => c.id == _categoryId))) {
      _categoryId = categories.first.id;
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.categoryTrendTitle), centerTitle: true),
      body: categories.isEmpty
          ? EmptyView(
              icon: Icons.donut_small_outlined,
              message: l10n.categoryTrendNoCategories,
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                _CategoryPicker(
                  categories: categories,
                  selectedId: _categoryId,
                  onChanged: (id) => setState(() => _categoryId = id),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (_categoryId != null)
                  _TrendBody(categoryId: _categoryId!),
              ],
            ),
    );
  }
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({
    required this.categories,
    required this.selectedId,
    required this.onChanged,
  });

  final List<Category> categories;
  final String? selectedId;
  final ValueChanged<String?> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return DropdownButtonFormField<String>(
      initialValue: selectedId,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.categoryTrendPickHint,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
        prefixIcon: const Icon(Icons.category_outlined),
      ),
      items: [
        for (final c in categories)
          DropdownMenuItem(
            value: c.id,
            child: Row(
              children: [
                Icon(CategoryIcons.resolve(c.iconKey),
                    color: Color(c.colorValue), size: 20),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(c.name, overflow: TextOverflow.ellipsis),
                ),
              ],
            ),
          ),
      ],
      onChanged: onChanged,
      dropdownColor: scheme.surfaceContainerHigh,
    );
  }
}

class _TrendBody extends ConsumerWidget {
  const _TrendBody({required this.categoryId});
  final String categoryId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final trendAsync = ref.watch(categoryTrendProvider(categoryId));
    final category = ref.watch(categoryLookupProvider)[categoryId];
    final color =
        category != null ? Color(category.colorValue) : AppColors.expense;

    return AsyncValueView(
      value: trendAsync,
      onRetry: () => ref.invalidate(categoryTrendProvider(categoryId)),
      data: (months) {
        final hasData = months.any((m) => m.spent > 0);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.show_chart_rounded, color: color),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  l10n.categoryTrendLast6,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(width: 6),
                InfoHint(
                  title: l10n.infoCategoryTrendTitle,
                  message: l10n.infoCategoryTrendBody,
                  size: 16,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            if (!hasData)
              EmptyView(
                icon: Icons.show_chart_rounded,
                message: l10n.categoryTrendEmpty,
              )
            else ...[
              _Stats(months: months),
              const SizedBox(height: AppSpacing.lg),
              Container(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm, AppSpacing.lg, AppSpacing.lg, AppSpacing.md),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.5),
                  ),
                ),
                child: SizedBox(
                  height: 240,
                  child: _LineChart(months: months, color: color),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats({required this.months});
  final List<MonthTotal> months;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final total = months.fold<double>(0, (s, m) => s + m.spent);
    final avg = total / months.length;
    // Trend arrow: last month vs. the average of the preceding ones.
    final last = months.last.spent;
    final prior = months.length > 1
        ? months
                .sublist(0, months.length - 1)
                .fold<double>(0, (s, m) => s + m.spent) /
            (months.length - 1)
        : last;
    final up = last > prior;
    final flat = (last - prior).abs() < 0.01;

    return Row(
      children: [
        Expanded(
          child: _Stat(label: l10n.categoryTrendMonthlyAverage, value: avg),
        ),
        Expanded(
          child: _Stat(label: l10n.categoryTrendTotal6, value: total),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.categoryTrendVsAverage,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 2),
            Icon(
              flat
                  ? Icons.trending_flat_rounded
                  : (up
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded),
              color: flat
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : (up ? AppColors.expense : AppColors.income),
            ),
          ],
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 2),
        Text(Formatters.money(value),
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w800)),
      ],
    );
  }
}

class _LineChart extends StatelessWidget {
  const _LineChart({required this.months, required this.color});
  final List<MonthTotal> months;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final maxValue =
        months.fold<double>(0, (m, t) => t.spent > m ? t.spent : m);
    final maxY = maxValue <= 0 ? 100.0 : maxValue * 1.25;

    return Semantics(
      label: l10n.categoryTrendSemantics([
        for (final m in months)
          '${Formatters.monthShort(m.month)}: ${Formatters.money(m.spent)}',
      ].join('; ')),
      excludeSemantics: true,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY,
          borderData: FlBorderData(show: false),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY / 4,
            getDrawingHorizontalLine: (_) => FlLine(
              color: theme.colorScheme.outlineVariant.withValues(alpha: 0.3),
              strokeWidth: 1,
            ),
          ),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: const AxisTitles(
                sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= months.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      Formatters.monthShort(months[i].month),
                      style: theme.textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (_) => theme.colorScheme.inverseSurface,
              getTooltipItems: (spots) => [
                for (final s in spots)
                  LineTooltipItem(
                    '${Formatters.monthShort(months[s.x.toInt()].month)}\n'
                    '${Formatters.money(s.y)}',
                    TextStyle(
                      color: theme.colorScheme.onInverseSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < months.length; i++)
                  FlSpot(i.toDouble(), months[i].spent),
              ],
              isCurved: true,
              color: color,
              barWidth: 3,
              dotData: FlDotData(
                show: true,
                getDotPainter: (spot, _, _, _) => FlDotCirclePainter(
                  radius: 3.5,
                  color: color,
                  strokeWidth: 0,
                ),
              ),
              belowBarData: BarAreaData(
                show: true,
                color: color.withValues(alpha: 0.12),
              ),
            ),
          ],
        ),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
      ),
    );
  }
}
