// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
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
        title: const Text('Relatórios'),
        actions: [
          IconButton(
            tooltip: 'Exportar CSV',
            icon: const Icon(Icons.ios_share),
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
        data: (totals) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Gastos dos últimos 6 meses',
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.md),
            SizedBox(height: 220, child: _TrendChart(totals: totals)),
            const SizedBox(height: AppSpacing.lg),
            for (final t in totals.reversed)
              ListTile(
                dense: true,
                contentPadding: EdgeInsets.zero,
                title: Text(Formatters.monthYear(t.month)),
                trailing: Text(Formatters.money(t.spent),
                    style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.expense)),
              ),
            const SizedBox(height: AppSpacing.md),
            FilledButton.tonalIcon(
              onPressed: () => _export(context, ref),
              icon: const Icon(Icons.ios_share),
              label: Text(
                  'Exportar ${Formatters.monthYear(ref.watch(selectedMonthProvider))} (CSV)'),
            ),
          ],
        ),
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
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(Formatters.monthShort(totals[i].month),
                      style: theme.textTheme.bodySmall),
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
                color: theme.colorScheme.primary,
                width: 18,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(6)),
              ),
            ]),
        ],
      ),
    );
  }
}
