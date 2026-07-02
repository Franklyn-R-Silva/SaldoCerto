// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../data/csv_exporter.dart';
import '../data/pdf_exporter.dart';
import 'reports_providers.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalsAsync = ref.watch(monthlyTotalsProvider);
    final isPrivate = ref.watch(privacyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Análise & Relatórios'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Exportar',
            icon: const Icon(Icons.ios_share_rounded),
            onSelected: (v) => _export(context, ref, asPdf: v == 'pdf'),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'csv', child: Text('Exportar CSV')),
              PopupMenuItem(value: 'pdf', child: Text('Exportar PDF')),
            ],
          ),
        ],
      ),
      body: AsyncValueView(
        value: totalsAsync,
        onRetry: () => ref.invalidate(monthlyTotalsProvider),
        data: (totals) {
          if (totals.isEmpty) {
            return const EmptyView(
              icon: Icons.analytics_outlined,
              message: 'Nenhum histórico disponível para gerar relatórios.',
            );
          }
          final reversed = totals.reversed.toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const _PeriodSelector(),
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
                      'Gastos dos últimos 6 meses',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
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
                child: Text(
                  'Histórico mensal detalhado',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < reversed.length; i++)
                StaggeredItem(
                  index: i + 4,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AnimatedPressCard(
                      borderRadius: BorderRadius.circular(14),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.md, vertical: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              Formatters.monthYear(reversed[i].month),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 300),
                              child: isPrivate
                                  ? const Text(
                                      'R\$ •••••',
                                      key: ValueKey('hidden_rep'),
                                      style: TextStyle(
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
                            borderRadius: BorderRadius.circular(16),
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
                            borderRadius: BorderRadius.circular(16),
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
    final range = ref.read(reportRangeProvider);
    final categories = ref.read(categoryLookupProvider);

    final List<Tx> txs;
    final String title;
    final String fileBase;
    if (range != null) {
      txs = ref.read(rangeReportProvider).asData?.value?.txs ?? const [];
      title = 'Período: ${Formatters.date(range.start)} a '
          '${Formatters.date(range.end)}';
      fileBase = 'saldocerto_${_iso(range.start)}_a_${_iso(range.end)}';
    } else {
      txs = ref.read(transactionsControllerProvider).asData?.value ?? const [];
      final month = ref.read(selectedMonthProvider);
      title = 'Relatório de ${Formatters.monthYear(month)}';
      fileBase =
          'saldocerto_${month.year}-${month.month.toString().padLeft(2, '0')}';
    }

    if (txs.isEmpty) {
      showErrorSnackBar(context, 'Nenhum lançamento no período para exportar.');
      return;
    }
    try {
      if (asPdf) {
        await exportTransactionsPdf(
          txs: txs,
          categories: categories,
          title: title,
          fileName: '$fileBase.pdf',
        );
      } else {
        await exportTransactionsCsv(
          txs: txs,
          categories: categories,
          fileName: '$fileBase.csv',
        );
      }
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, mapError(e).message);
    }
  }

  static String _iso(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final range = ref.watch(reportRangeProvider);

    if (range == null) {
      return OutlinedButton.icon(
        onPressed: () => _pick(context, ref),
        icon: const Icon(Icons.date_range_rounded),
        label: const Text('Escolher período personalizado'),
        style: OutlinedButton.styleFrom(
          minimumSize: const Size.fromHeight(48),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      );
    }

    final report = ref.watch(rangeReportProvider);
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(16),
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
                tooltip: 'Alterar',
                icon: const Icon(Icons.edit_calendar_rounded, size: 20),
                onPressed: () => _pick(context, ref),
              ),
              IconButton(
                tooltip: 'Limpar período',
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
            error: (_, _) => Text('Erro ao carregar o período.',
                style: TextStyle(color: scheme.error)),
            data: (r) => r == null
                ? const SizedBox.shrink()
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _RangeStat('Receitas', r.income, AppColors.income),
                        _RangeStat('Despesas', r.spent, AppColors.expense),
                        _RangeStat('Saldo', r.income - r.spent,
                            scheme.onSurface),
                        _RangeStat('Lançamentos', r.txs.length.toDouble(),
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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final avgSpent = totals.fold<double>(0, (sum, t) => sum + t.spent) / totals.length;
    final maxMonth = totals.reduce((a, b) => a.spent > b.spent ? a : b);
    final minMonth = totals.reduce((a, b) => a.spent < b.spent ? a : b);

    return AnimatedPressCard(
      borderRadius: BorderRadius.circular(20),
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
          borderRadius: BorderRadius.circular(20),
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
                  'Resumo Executivo do Período',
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
                    label: 'Média Mensal',
                    value: avgSpent,
                    isPrivate: isPrivate,
                    color: scheme.onSurface,
                  ),
                ),
                Expanded(
                  child: _SummaryStat(
                    label: 'Maior Gasto (${Formatters.monthShort(maxMonth.month)})',
                    value: maxMonth.spent,
                    isPrivate: isPrivate,
                    color: AppColors.expense,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            _SummaryStat(
              label: 'Menor Gasto (${Formatters.monthShort(minMonth.month)})',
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
          duration: const Duration(milliseconds: 300),
          child: isPrivate
              ? Text(
                  'R\$ •••••',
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
    final maxSpent =
        totals.fold<double>(0, (m, t) => t.spent > m ? t.spent : m);
    final maxY = maxSpent <= 0 ? 100.0 : maxSpent * 1.25;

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
                if (i < 0 || i >= totals.length) return const SizedBox.shrink();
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
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: totals[i].spent,
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    theme.colorScheme.primary.withValues(alpha: 0.6),
                    theme.colorScheme.primary,
                  ],
                ),
                width: 22,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(8)),
              ),
            ]),
        ],
      ),
      duration: const Duration(milliseconds: 700),
      curve: Curves.easeOutCubic,
    );
  }
}
