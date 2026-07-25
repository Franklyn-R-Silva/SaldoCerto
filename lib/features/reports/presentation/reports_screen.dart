// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/purchases/premium_access.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../settings/presentation/premium_screen.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../data/csv_exporter.dart';
import '../data/pdf_exporter.dart';
import 'annual_recap_screen.dart';
import 'category_trend_screen.dart';
import 'reports_providers.dart';
import 'tag_report_screen.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final totalsAsync = ref.watch(monthlyTotalsProvider);
    final isPrivate = ref.watch(privacyProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.reportsTitle),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            tooltip: l10n.reportsExportTooltip,
            icon: const Icon(Icons.ios_share_rounded),
            onSelected: (v) => _export(context, ref, asPdf: v == 'pdf'),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'csv', child: Text(l10n.reportsExportCsv)),
              PopupMenuItem(value: 'pdf', child: Text(l10n.reportsExportPdf)),
            ],
          ),
        ],
      ),
      body: AsyncValueView(
        value: totalsAsync,
        onRetry: () => ref.invalidate(monthlyTotalsProvider),
        data: (totals) {
          if (totals.isEmpty) {
            return EmptyView(
              icon: Icons.analytics_outlined,
              message: l10n.reportsEmpty,
            );
          }
          final reversed = totals.reversed.toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const _PeriodSelector(),
              const SizedBox(height: AppSpacing.md),
              _ReportNav(
                icon: Icons.sell_outlined,
                label: l10n.tagReportTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const TagReportScreen()),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              _ReportNav(
                icon: Icons.calendar_month_outlined,
                label: l10n.annualRecapTitle,
                onTap: () {
                  if (ensurePremiumAccess(context,
                      allowed: ref.read(premiumUnlockedProvider))) {
                    Navigator.of(context).push(MaterialPageRoute<void>(
                        builder: (_) => const AnnualRecapScreen()));
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
              _ReportNav(
                icon: Icons.show_chart_rounded,
                label: l10n.categoryTrendTitle,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const CategoryTrendScreen()),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              StaggeredItem(
                index: 0,
                child: _ExecutiveSummaryCard(totals: totals, isPrivate: isPrivate),
              ),
              const SizedBox(height: AppSpacing.lg),
              StaggeredItem(
                index: 1,
                child: Row(
                  children: [
                    Icon(Icons.trending_up_rounded,
                        color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.reportsLast6Months,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(width: 6),
                    InfoHint(
                      title: l10n.infoTrendTitle,
                      message: l10n.infoTrendBody,
                      size: 16,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 2,
                child: AnimatedPressCard(
                  pressedScale: 0.99,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Theme.of(context).colorScheme.surfaceContainerLow,
                          Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest
                              .withValues(alpha: 0.4),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Theme.of(context)
                            .colorScheme
                            .outlineVariant
                            .withValues(alpha: 0.5),
                      ),
                    ),
                    child: SizedBox(
                      height: 230,
                      child: _TrendChart(totals: totals),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaggeredItem(
                index: 3,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.reportsMonthlyHistory,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                    ),
                    const SizedBox(width: 4),
                    InfoHint(
                      title: l10n.infoMonthlyHistoryTitle,
                      message: l10n.infoMonthlyHistoryBody,
                      size: 15,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < reversed.length; i++)
                StaggeredItem(
                  index: i + 4,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AnimatedPressCard(
                      borderRadius: BorderRadius.circular(AppRadii.md),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(AppRadii.md),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              Formatters.monthYear(reversed[i].month),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            AnimatedSwitcher(
                              duration: AppMotion.base,
                              child: isPrivate
                                  ? Text(
                                      Formatters.masked(),
                                      key: const ValueKey('hidden_rep'),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.expense,
                                      ),
                                    )
                                  : AnimatedNumber(
                                      key: ValueKey('visible_${reversed[i].month}'),
                                      value: reversed[i].spent,
                                      formatter: Formatters.money,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.expense,
                                      ),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              StaggeredItem(
                index: reversed.length + 4,
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => _export(context, ref, asPdf: false),
                        icon: const Icon(Icons.grid_on_rounded),
                        label: const Text('CSV'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: () => _export(context, ref, asPdf: true),
                        icon: const Icon(Icons.picture_as_pdf_rounded),
                        label: const Text('PDF'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadii.lg),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  /// Exports the custom range when one is selected, otherwise the current month.
  Future<void> _export(BuildContext context, WidgetRef ref,
      {required bool asPdf}) async {
    final l10n = AppLocalizations.of(context);
    final range = ref.read(reportRangeProvider);
    final categories = ref.read(categoryLookupProvider);

    final List<Tx> txs;
    final String title;
    final String fileBase;
    if (range != null) {
      // Await the range report so exporting while it's still loading doesn't
      // fall through to a false "nothing to export".
      final report = await ref.read(rangeReportProvider.future);
      if (!context.mounted) return;
      txs = report?.txs ?? const [];
      title = l10n.reportsPeriodRange(
        Formatters.date(range.start),
        Formatters.date(range.end),
      );
      fileBase =
          'saldocerto_${Formatters.isoDate(range.start)}_a_${Formatters.isoDate(range.end)}';
    } else {
      txs = ref.read(transactionsControllerProvider).asData?.value ?? const [];
      final month = ref.read(selectedMonthProvider);
      title = l10n.reportsReportOf(Formatters.monthYear(month));
      fileBase =
          'saldocerto_${month.year}-${month.month.toString().padLeft(2, '0')}';
    }

    if (txs.isEmpty) {
      showErrorSnackBar(context, l10n.reportsNothingToExport);
      return;
    }
    try {
      if (asPdf) {
        await exportTransactionsPdf(
          l10n: l10n,
          txs: txs,
          categories: categories,
          title: title,
          fileName: '$fileBase.pdf',
        );
      } else {
        await exportTransactionsCsv(
          l10n: l10n,
          txs: txs,
          categories: categories,
          fileName: '$fileBase.csv',
        );
      }
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
    }
  }

}

/// Custom report period picker + summary. When a range is set it shows the
/// totals for that range and the export buttons target it.
class _PeriodSelector extends ConsumerWidget {
  const _PeriodSelector();

  Future<void> _pick(BuildContext context, WidgetRef ref) async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 1, 12, 31),
      initialDateRange: ref.read(reportRangeProvider),
    );
    if (picked != null) ref.read(reportRangeProvider.notifier).set(picked);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final range = ref.watch(reportRangeProvider);

    if (range == null) {
      return OutlinedButton.icon(
        onPressed: () => _pick(context, ref),
        icon: const Icon(Icons.date_range_rounded),
        label: Text(l10n.reportsChooseCustomPeriod),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
        ),
      );
    }

    final report = ref.watch(rangeReportProvider);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.date_range_rounded, color: scheme.primary, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '${Formatters.date(range.start)} — ${Formatters.date(range.end)}',
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              IconButton(
                tooltip: l10n.reportsChange,
                icon: const Icon(Icons.edit_calendar_rounded, size: 20),
                onPressed: () => _pick(context, ref),
              ),
              IconButton(
                tooltip: l10n.reportsClearPeriod,
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () =>
                    ref.read(reportRangeProvider.notifier).clear(),
              ),
            ],
          ),
          report.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: LinearProgressIndicator(),
            ),
            error: (_, _) => Text(l10n.reportsPeriodLoadError,
                style: TextStyle(color: scheme.error)),
            data: (r) => r == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _RangeStat(l10n.reportsIncome, r.income,
                            AppColors.income),
                        _RangeStat(l10n.reportsExpenses, r.spent,
                            AppColors.expense),
                        _RangeStat(l10n.reportsBalance, r.income - r.spent,
                            scheme.onSurface),
                        _RangeStat(l10n.reportsEntries,
                            r.txs.length.toDouble(),
                            scheme.onSurfaceVariant,
                            isCount: true),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RangeStat extends StatelessWidget {
  const _RangeStat(this.label, this.value, this.color, {this.isCount = false});
  final String label;
  final double value;
  final Color color;
  final bool isCount;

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
        Text(
          isCount ? value.toInt().toString() : Formatters.money(value),
          style: theme.textTheme.bodyMedium
              ?.copyWith(fontWeight: FontWeight.w800, color: color),
        ),
      ],
    );
  }
}

class _ExecutiveSummaryCard extends StatelessWidget {
  const _ExecutiveSummaryCard({required this.totals, required this.isPrivate});
  final List<MonthTotal> totals;
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final avgSpent = totals.fold<double>(0, (sum, t) => sum + t.spent) / totals.length;
    final maxMonth = totals.reduce((a, b) => a.spent > b.spent ? a : b);
    final minMonth = totals.reduce((a, b) => a.spent < b.spent ? a : b);

    return AnimatedPressCard(
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primaryContainer.withValues(alpha: 0.6),
              scheme.surfaceContainerHighest.withValues(alpha: 0.8),
            ],
          ),
          borderRadius: BorderRadius.circular(AppRadii.xl),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.2)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.insights_rounded, color: scheme.primary, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Text(
                  l10n.reportsExecutiveSummary,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: _SummaryStat(
                    label: l10n.reportsMonthlyAverage,
                    value: avgSpent,
                    isPrivate: isPrivate,
                    color: scheme.onSurface,
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: l10n.reportsHighestSpending(
                        Formatters.monthShort(maxMonth.month)),
                    value: maxMonth.spent,
                    isPrivate: isPrivate,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _SummaryStat(
              label: l10n.reportsLowestSpending(
                  Formatters.monthShort(minMonth.month)),
              value: minMonth.spent,
              isPrivate: isPrivate,
              color: AppColors.income,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryStat extends StatelessWidget {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.isPrivate,
    required this.color,
  });

  final String label;
  final double value;
  final bool isPrivate;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 2),
        AnimatedSwitcher(
          duration: AppMotion.base,
          child: isPrivate
              ? Text(
                  Formatters.masked(),
                  key: ValueKey('hidden_$label'),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                )
              : AnimatedNumber(
                  key: ValueKey('visible_$label'),
                  value: value,
                  formatter: Formatters.money,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: color,
                  ),
                ),
        ),
      ],
    );
  }
}

class _TrendChart extends StatelessWidget {
  const _TrendChart({required this.totals});
  final List<MonthTotal> totals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final maxValue = totals.fold<double>(
        0,
        (m, t) =>
            [m, t.spent, t.income].reduce((a, b) => a > b ? a : b));
    final maxY = maxValue <= 0 ? 100.0 : maxValue * 1.25;

    return Semantics(
      // O gráfico é decorativo para leitores de tela; expomos o resumo textual
      // (gasto e receita por mês) para os dados não ficarem apenas nas barras.
      label: l10n.reportsTrendSemantics([
        for (final t in totals)
          '${Formatters.monthShort(t.month)}: '
              '${l10n.reportsExpenses} ${Formatters.money(t.spent)}, '
              '${l10n.reportsIncome} ${Formatters.money(t.income)}',
      ].join('; ')),
      excludeSemantics: true,
      child: Column(
        children: [
          Expanded(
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
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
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
                        width: 11,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
                      ),
                      BarChartRodData(
                        toY: totals[i].income,
                        color: AppColors.income,
                        width: 11,
                        borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6)),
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
                  color: AppColors.expense, label: l10n.reportsExpenses),
              const SizedBox(width: AppSpacing.md),
              _LegendDot(
                  color: AppColors.income, label: l10n.reportsIncome),
            ],
          ),
        ],
      ),
    );
  }
}

/// A tappable card linking to a sub-report (spending by tag, annual recap…).
class _ReportNav extends StatelessWidget {
  const _ReportNav(
      {required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AnimatedPressCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: 14),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
              color: scheme.outlineVariant.withValues(alpha: 0.5)),
        ),
        child: Row(
          children: [
            Icon(icon, color: scheme.primary, size: 22),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Text(label,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w600)),
            ),
            Icon(Icons.chevron_right_rounded, color: scheme.onSurfaceVariant),
          ],
        ),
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
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
