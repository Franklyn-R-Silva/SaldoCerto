// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../data/csv_exporter.dart';
import 'reports_providers.dart';

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final totalsAsync = ref.watch(monthlyTotalsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Análise & Relatórios'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Exportar CSV',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: () => _export(context, ref),
          ),
        ],
      ),
      body: totalsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: mapError(e).message,
          onRetry: () => ref.invalidate(monthlyTotalsProvider),
        ),
        data: (totals) {
          final reversed = totals.reversed.toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              StaggeredItem(
                index: 0,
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
                index: 1,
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
                index: 2,
                child: Text(
                  'Histórico mensal',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              for (var i = 0; i < reversed.length; i++)
                StaggeredItem(
                  index: i + 3,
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
                            AnimatedNumber(
                              value: reversed[i].spent,
                              formatter: Formatters.money,
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.expense,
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
                index: reversed.length + 3,
                child: AnimatedPressCard(
                  onTap: () => _export(context, ref),
                  borderRadius: BorderRadius.circular(16),
                  child: FilledButton.tonalIcon(
                    onPressed: () => _export(context, ref),
                    icon: const Icon(Icons.ios_share_rounded),
                    label: Text(
                        'Exportar ${Formatters.monthYear(ref.watch(selectedMonthProvider))} (CSV)'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final txs = ref.read(transactionsControllerProvider).asData?.value ?? [];
    if (txs.isEmpty) {
      showErrorSnackBar(context, 'Nenhum lançamento no mês para exportar.');
      return;
    }
    final month = ref.read(selectedMonthProvider);
    try {
      await exportTransactionsCsv(
        txs: txs,
        categories: ref.read(categoryLookupProvider),
        fileName:
            'saldocerto_${month.year}-${month.month.toString().padLeft(2, '0')}.csv',
      );
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, mapError(e).message);
    }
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
