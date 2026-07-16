// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import 'annual_recap_provider.dart';

/// "Your year in numbers": totals, savings rate, a 12-month spend chart and the
/// year's top categories and tags. Year is switchable.
class AnnualRecapScreen extends ConsumerStatefulWidget {
  const AnnualRecapScreen({super.key});

  @override
  ConsumerState<AnnualRecapScreen> createState() => _AnnualRecapScreenState();
}

class _AnnualRecapScreenState extends ConsumerState<AnnualRecapScreen> {
  late int _year = DateTime.now().year;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final recapAsync = ref.watch(annualRecapProvider(_year));
    final isPrivate = ref.watch(privacyProvider);
    final lookup = ref.watch(categoryLookupProvider);
    final thisYear = DateTime.now().year;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.annualRecapTitle), centerTitle: true),
      body: Column(
        children: [
          // Year switcher.
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left_rounded),
                  onPressed: () => setState(() => _year -= 1),
                ),
                Text('$_year',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w800)),
                IconButton(
                  icon: const Icon(Icons.chevron_right_rounded),
                  onPressed: _year >= thisYear
                      ? null
                      : () => setState(() => _year += 1),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: AsyncValueView(
              value: recapAsync,
              onRetry: () => ref.invalidate(annualRecapProvider(_year)),
              data: (recap) {
                if (recap.isEmpty) {
                  return EmptyView(
                    icon: Icons.calendar_month_outlined,
                    message: l10n.annualRecapEmpty,
                  );
                }
                final cats = recap.byCategoryId.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));
                final tags = recap.byTag.entries.toList()
                  ..sort((a, b) => b.value.compareTo(a.value));

                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            label: l10n.reportsIncome,
                            value: recap.income,
                            color: AppColors.income,
                            isPrivate: isPrivate,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: _StatCard(
                            label: l10n.reportsExpenses,
                            value: recap.expense,
                            color: AppColors.expense,
                            isPrivate: isPrivate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _SavingsCard(rate: recap.savingsRate),
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.annualRecapMonthlySpend,
                        style: theme.textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                        height: 180,
                        child: _MonthlyChart(monthly: recap.monthlySpent)),
                    if (cats.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text(l10n.annualRecapTopCategories,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: AppSpacing.sm),
                      for (final e in cats.take(5))
                        _RankRow(
                          label: lookup[e.key]?.name ?? l10n.txNoCategory,
                          color: lookup[e.key] != null
                              ? Color(lookup[e.key]!.colorValue)
                              : theme.colorScheme.outline,
                          value: e.value,
                          isPrivate: isPrivate,
                        ),
                    ],
                    if (tags.isNotEmpty) ...[
                      const SizedBox(height: AppSpacing.lg),
                      Text(l10n.annualRecapTopTags,
                          style: theme.textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: AppSpacing.sm),
                      for (var i = 0; i < tags.take(5).length; i++)
                        _RankRow(
                          label: '#${tags[i].key}',
                          color: Color(CategoryIcons
                              .palette[i % CategoryIcons.palette.length]),
                          value: tags[i].value,
                          isPrivate: isPrivate,
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
    required this.isPrivate,
  });
  final String label;
  final double value;
  final Color color;
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(isPrivate ? Formatters.masked() : Formatters.money(value),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class _SavingsCard extends StatelessWidget {
  const _SavingsCard({required this.rate});
  final double rate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final positive = rate >= 0;
    final color = positive ? AppColors.income : AppColors.expense;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: Row(
        children: [
          Icon(positive ? Icons.savings_rounded : Icons.warning_amber_rounded,
              color: color),
          const SizedBox(width: AppSpacing.md),
          Flexible(
            child: Text(l10n.annualRecapSavingsRate,
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 4),
          InfoHint(
            title: l10n.infoSavingsRateTitle,
            message: l10n.infoSavingsRateBody,
            size: 16,
          ),
          const Spacer(),
          Text('${(rate * 100).round()}%',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800, color: color)),
        ],
      ),
    );
  }
}

class _RankRow extends StatelessWidget {
  const _RankRow({
    required this.label,
    required this.color,
    required this.value,
    required this.isPrivate,
  });
  final String label;
  final Color color;
  final double value;
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
          Text(isPrivate ? Formatters.masked() : Formatters.money(value),
              style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700, color: AppColors.expense)),
        ],
      ),
    );
  }
}

class _MonthlyChart extends StatelessWidget {
  const _MonthlyChart({required this.monthly});
  final List<double> monthly;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxV = monthly.fold<double>(0, (m, v) => v > m ? v : m);
    final maxY = maxV <= 0 ? 100.0 : maxV * 1.25;

    return BarChart(
      BarChartData(
        maxY: maxY,
        borderData: FlBorderData(show: false),
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                final i = value.toInt();
                if (i < 0 || i >= 12) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text('${i + 1}',
                      style: theme.textTheme.labelSmall),
                );
              },
            ),
          ),
        ),
        barGroups: [
          for (var i = 0; i < 12; i++)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: monthly[i],
                color: AppColors.expense,
                width: 10,
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(4)),
              ),
            ]),
        ],
      ),
      duration: const Duration(milliseconds: 600),
      curve: Curves.easeOutCubic,
    );
  }
}
