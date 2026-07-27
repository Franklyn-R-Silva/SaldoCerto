// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/privacy/privacy_provider.dart';
import 'package:saldocerto/core/widgets/month_switcher.dart';
import 'package:saldocerto/core/widgets/state_views.dart';
import 'package:saldocerto/features/budget/domain/category_icons.dart';
import 'package:saldocerto/features/reports/application/tag_report_provider.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Spending grouped by transaction tag for the selected month: a donut plus a
/// ranked list with each tag's total and share. Reuses [tagSpendProvider].
class TagReportScreen extends ConsumerWidget {
  const TagReportScreen({super.key});

  Color _colorFor(int index) => Color(CategoryIcons.palette[index % CategoryIcons.palette.length]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tags = ref.watch(tagSpendProvider);
    final total = ref.watch(tagSpendTotalProvider);
    final isPrivate = ref.watch(privacyProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.tagReportTitle), centerTitle: true),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: MonthSwitcher(),
          ),
          const Divider(height: 1),
          Expanded(
            child: tags.isEmpty
                ? EmptyView(icon: Icons.sell_outlined, message: l10n.tagReportEmpty)
                : ListView(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    children: [
                      SizedBox(
                        height: 180,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            PieChart(
                              PieChartData(
                                sectionsSpace: 3,
                                centerSpaceRadius: 52,
                                sections: [
                                  for (var i = 0; i < tags.length; i++)
                                    PieChartSectionData(
                                      value: tags[i].spent,
                                      color: _colorFor(i),
                                      radius: 24,
                                      showTitle: false,
                                    ),
                                ],
                              ),
                            ),
                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.dashboardTotal,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                                Text(
                                  isPrivate ? Formatters.masked() : Formatters.moneyCompact(total),
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      for (var i = 0; i < tags.length; i++)
                        _TagRow(
                          color: _colorFor(i),
                          tag: tags[i].tag,
                          spent: tags[i].spent,
                          percent: total <= 0 ? 0 : tags[i].spent / total,
                          isPrivate: isPrivate,
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({
    required this.color,
    required this.tag,
    required this.spent,
    required this.percent,
    required this.isPrivate,
  });

  final Color color;
  final String tag;
  final double spent;
  final double percent;
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  '#$tag',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              Text(
                isPrivate ? Formatters.masked() : Formatters.money(spent),
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700, color: AppColors.expense),
              ),
              const SizedBox(width: AppSpacing.sm),
              SizedBox(
                width: 42,
                child: Text(
                  '${(percent * 100).round()}%',
                  textAlign: TextAlign.end,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
