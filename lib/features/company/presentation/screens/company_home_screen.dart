// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/widgets/money_line_item.dart';
import 'package:saldocerto/core/widgets/month_switcher.dart';
import 'package:saldocerto/features/company/application/company_providers.dart';
import 'package:saldocerto/features/company/domain/models/company.dart';
import 'package:saldocerto/features/company/domain/models/company_cash_flow.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// The company (business) home — a different dashboard from the personal
/// "saldo seguro": cash flow, profit/margin, payables/receivables and a rough
/// billing/tax snapshot for the regime (MEI/Simples).
class CompanyHomeScreen extends ConsumerWidget {
  const CompanyHomeScreen({super.key, this.scrollController});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final company = ref.watch(activeCompanyProvider);
    final income = ref.watch(companyIncomeProvider);
    final expense = ref.watch(companyExpenseProvider);
    final net = ref.watch(companyNetProvider);
    final margin = ref.watch(companyMarginProvider);
    final proLabore = ref.watch(companyProLaboreProvider);
    final billing = ref.watch(companyBillingProvider);
    final pending = ref.watch(companyPendingProvider).asData?.value ?? const [];
    final aging = ref.watch(companyAgingProvider);
    final cashFlow = ref.watch(companyCashFlowProvider);

    return ListView(
      controller: scrollController,
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        const MonthSwitcher(),
        const SizedBox(height: AppSpacing.md),
        _CashFlowCard(income: income, expense: expense, net: net, proLabore: proLabore),
        const SizedBox(height: AppSpacing.md),
        _ProfitCard(net: net, margin: margin),
        const SizedBox(height: AppSpacing.md),
        _PayablesCard(
          pendingCount: pending.length,
          payable: aging.payable,
          receivable: aging.receivable,
          overduePayable: aging.overduePayable,
          overdueReceivable: aging.overdueReceivable,
        ),
        if (pending.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.md),
          _CashFlowProjectionCard(projection: cashFlow),
        ],
        const SizedBox(height: AppSpacing.md),
        if ((company?.taxRegime ?? TaxRegime.none) != TaxRegime.none) _BillingCard(billing: billing),
      ],
    );
  }
}

class _CashFlowCard extends StatelessWidget {
  const _CashFlowCard({required this.income, required this.expense, required this.net, this.proLabore = 0});
  final double income;
  final double expense;
  final double net;
  final double proLabore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.companyCashFlowTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            MoneyLineItem(label: l10n.companyInflows, value: income, color: AppColors.income),
            MoneyLineItem(label: l10n.companyOutflows, value: expense, color: AppColors.expense),
            if (proLabore > 0)
              Padding(
                padding: const EdgeInsets.only(left: AppSpacing.md),
                child: MoneyLineItem(
                  label: l10n.companyProLaboreIncluded,
                  value: proLabore,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
            const Divider(height: AppSpacing.lg),
            MoneyLineItem(
              label: l10n.companyOperatingBalance,
              value: net,
              color: net >= 0 ? AppColors.income : AppColors.expense,
              bold: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProfitCard extends StatelessWidget {
  const _ProfitCard({required this.net, required this.margin});
  final double net;
  final double margin;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pct = (margin * 100).toStringAsFixed(0);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.companyMonthResult, style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    Formatters.money(net),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: net >= 0 ? AppColors.income : AppColors.expense,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(l10n.companyMargin, style: Theme.of(context).textTheme.bodySmall),
                Text('$pct%', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PayablesCard extends StatelessWidget {
  const _PayablesCard({
    required this.pendingCount,
    required this.payable,
    required this.receivable,
    required this.overduePayable,
    required this.overdueReceivable,
  });
  final int pendingCount;
  final double payable;
  final double receivable;

  /// Company bills already past due — overdue debt.
  final double overduePayable;

  /// Receivables already past due — the customer is the one who is late. Income
  /// color, not a warning: it isn't the company's debt.
  final double overdueReceivable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.companyPayablesTitle, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            if (pendingCount == 0)
              Text(l10n.companyNoPending, style: Theme.of(context).textTheme.bodyMedium)
            else ...[
              MoneyLineItem(label: l10n.companyToPay, value: payable, color: AppColors.expense),
              MoneyLineItem(label: l10n.companyToReceive, value: receivable, color: AppColors.income),
              if (overduePayable > 0 || overdueReceivable > 0) ...[
                const Divider(height: AppSpacing.lg),
                // Split by direction: what the company failed to pay is debt
                // (amber); what the customer failed to pay is not.
                if (overduePayable > 0)
                  MoneyLineItem(
                    label: l10n.companyOverduePayable,
                    value: overduePayable,
                    color: AppColors.warning,
                    bold: true,
                  ),
                if (overdueReceivable > 0)
                  MoneyLineItem(
                    label: l10n.companyOverdueReceivable,
                    value: overdueReceivable,
                    color: AppColors.income,
                    bold: true,
                  ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

/// Projected cash flow: pending payables/receivables bucketed by due-date
/// horizon, with the net expected movement in each. A planning hint, not a
/// guaranteed forecast — it only reflects items already logged as pending.
class _CashFlowProjectionCard extends StatelessWidget {
  const _CashFlowProjectionCard({required this.projection});
  final CashFlowProjection projection;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final rows = <(String, CashFlowBucket, Color?)>[
      (l10n.companyCashFlowOverdue, projection.overdue, AppColors.warning),
      (l10n.companyCashFlowNext7, projection.next7, null),
      (l10n.companyCashFlowNext30, projection.next30, null),
      (l10n.companyCashFlowLater, projection.later, null),
      (l10n.companyCashFlowNoDate, projection.noDate, null),
    ];
    final net = projection.netTotal;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.companyCashFlowProjectionTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            for (final (label, bucket, accent) in rows)
              if (!bucket.isEmpty)
                MoneyLineItem(
                  label: label,
                  value: bucket.net,
                  color: accent ?? (bucket.net >= 0 ? AppColors.income : AppColors.expense),
                ),
            const Divider(height: AppSpacing.lg),
            MoneyLineItem(
              label: l10n.companyCashFlowNet,
              value: net,
              color: net >= 0 ? AppColors.income : AppColors.expense,
              bold: true,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.companyCashFlowNote,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}

class _BillingCard extends StatelessWidget {
  const _BillingCard({required this.billing});
  final CompanyBilling billing;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final regimeLabel = billing.regime == TaxRegime.mei ? l10n.companyRegimeMei : l10n.companyRegimeSimples;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.companyBillingTitle(regimeLabel), style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.sm),
            MoneyLineItem(label: l10n.companyMonthRevenue, value: billing.monthRevenue, color: AppColors.income),
            if (billing.annualCeiling case final ceiling?) ...[
              const SizedBox(height: AppSpacing.sm),
              LinearProgressIndicator(
                value: billing.ceilingUsage,
                minHeight: 8,
                borderRadius: BorderRadius.circular(4),
                color: billing.annualizedRevenue >= ceiling
                    ? AppColors.expense
                    : (billing.ceilingUsage >= 0.8 ? AppColors.warning : null),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                l10n.companyAnnualProjection(Formatters.money(billing.annualizedRevenue), Formatters.money(ceiling)),
                style: Theme.of(context).textTheme.bodySmall,
              ),
              if (billing.ceilingUsage >= 0.8) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  billing.annualizedRevenue >= ceiling
                      ? l10n.companyCeilingExceeded((billing.annualizedRevenue / ceiling * 100).toStringAsFixed(0))
                      : l10n.companyCeilingWarning((billing.annualizedRevenue / ceiling * 100).toStringAsFixed(0)),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: billing.annualizedRevenue >= ceiling ? AppColors.expense : AppColors.warning,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
            if (billing.monthlyDas > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              MoneyLineItem(label: l10n.companyMonthlyDas, value: billing.monthlyDas, color: AppColors.warning),
            ],
            if (billing.taxReserve > 0) ...[
              const SizedBox(height: AppSpacing.sm),
              MoneyLineItem(label: l10n.companyTaxReserve, value: billing.taxReserve, color: AppColors.warning),
            ],
            const SizedBox(height: AppSpacing.xs),
            Text(
              l10n.companyEstimateDisclaimer,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
