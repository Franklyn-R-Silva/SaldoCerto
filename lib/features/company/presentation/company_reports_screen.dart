// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/async_value_view.dart';
import '../domain/company_category.dart';
import '../domain/company_dre.dart';
import '../domain/company_tx.dart';
import 'company_categories_controller.dart';
import 'company_month_bar.dart';
import 'company_providers.dart';

/// A simplified managerial DRE for the selected month: gross revenue, expenses
/// by category and the operating result. Reachable from the company drawer.
class CompanyReportsScreen extends ConsumerWidget {
  const CompanyReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(companyTransactionsControllerProvider);
    final cats =
        ref.watch(companyCategoriesControllerProvider).asData?.value ??
            const <CompanyCategory>[];
    final names = {for (final c in cats) c.id: c.name};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.companyReports)),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: CompanyMonthBar(),
          ),
          Expanded(
            child: AsyncValueView<List<CompanyTx>>(
              value: async,
              onRetry: () =>
                  ref.invalidate(companyTransactionsControllerProvider),
              data: (txs) {
                final settled = [for (final t in txs) if (!t.isPending) t];
                if (settled.isEmpty) {
                  return Center(child: Text(l10n.companyDreEmpty));
                }
                final dre = buildDre(settled, names,
                    uncategorizedLabel: l10n.companyNoCategory);
                return ListView(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(l10n.companyDreTitle,
                                style:
                                    Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: AppSpacing.sm),
                            _Line(
                                label: l10n.companyDreGrossRevenue,
                                value: dre.grossRevenue,
                                color: AppColors.income,
                                bold: true),
                            const Divider(height: AppSpacing.lg),
                            Text(l10n.companyDreExpenses,
                                style: Theme.of(context).textTheme.bodySmall),
                            const SizedBox(height: AppSpacing.xs),
                            for (final line in dre.expensesByCategory)
                              _Line(
                                  label: line.label,
                                  value: line.amount,
                                  color: AppColors.expense),
                            const Divider(height: AppSpacing.lg),
                            _Line(
                              label: l10n.companyDreResult,
                              value: dre.netResult,
                              color: dre.netResult >= 0
                                  ? AppColors.income
                                  : AppColors.expense,
                              bold: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(l10n.companyDreTaxNote,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant)),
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

class _Line extends StatelessWidget {
  const _Line(
      {required this.label,
      required this.value,
      required this.color,
      this.bold = false});

  final String label;
  final double value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final weight = bold ? FontWeight.w700 : FontWeight.w500;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(label,
                  style: Theme.of(context).textTheme.bodyMedium)),
          Text(Formatters.money(value),
              style: Theme.of(context)
                  .textTheme
                  .bodyLarge
                  ?.copyWith(color: color, fontWeight: weight)),
        ],
      ),
    );
  }
}
