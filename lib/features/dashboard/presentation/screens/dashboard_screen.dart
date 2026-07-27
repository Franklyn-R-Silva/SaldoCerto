// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/config/feature_flags.dart';
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/widgets/animations/staggered_item.dart';
import 'package:saldocerto/core/widgets/app_snackbar.dart';
import 'package:saldocerto/core/widgets/month_switcher.dart';
import 'package:saldocerto/core/widgets/state_views.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/balance_card.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/budget_progress_section.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/charts_carousel.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/credit_cards_section.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/getting_started_card.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/method_503020_section.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/month_forecast_card.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/period_spending_cards.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/remove_ads_card.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/safe_to_spend_card.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/smart_assistant_banner.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/profile/presentation/widgets/edit_salary_sheet.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key, this.scrollController});

  /// Owned by [MainShell] so re-tapping the "Início" tab can scroll this list
  /// back to the top. Optional so the screen still works when used standalone.
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final txsAsync = ref.watch(transactionsControllerProvider);

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(profileProvider);
        ref.invalidate(categoriesControllerProvider);
        ref.invalidate(recurringControllerProvider);
        ref.invalidate(accountsControllerProvider);
        ref.invalidate(transactionsControllerProvider);
        try {
          await Future.wait([
            ref.read(profileProvider.future),
            ref.read(categoriesControllerProvider.future),
            ref.read(recurringControllerProvider.future),
            ref.read(accountsControllerProvider.future),
            ref.read(transactionsControllerProvider.future),
          ]);
        } catch (e) {
          // A failed refresh (offline / expired session) must not silently
          // complete as if it succeeded.
          if (context.mounted) {
            showErrorSnackBar(context, localizeError(context, e));
          }
        }
      },
      child: ListView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
        children: [
          const StaggeredItem(index: 0, child: MonthSwitcher()),
          const SizedBox(height: AppSpacing.sm),
          if (txsAsync.isLoading && !txsAsync.hasValue)
            const LoadingView(showMonthBar: false)
          else ...[
            // ── Hero: a resposta opinativa — quanto posso gastar HOJE sem
            // furar o mês. É a porta de entrada do app e casa com a promessa
            // da loja ("saiba quanto pode gastar hoje, sem seu banco"). Some
            // (SizedBox.shrink) fora do mês atual ou sem renda — e aí o quadro
            // de saldo abaixo passa a ser o primeiro card — e fica atrás de uma
            // flag reversível de compilação.
            if (kSafeToSpendToday) const StaggeredItem(index: 1, child: SafeToSpendCard()),

            // ── Situação: o quadro do mês — quanto entrou, saiu e sobrou.
            const StaggeredItem(index: 2, child: _BalanceSection()),
            const SizedBox(height: AppSpacing.md),

            // ── Precisa de atenção: itens acionáveis, do mais urgente ao nudge.
            // Activation checklist for new users; hides itself once complete or
            // dismissed (carries its own bottom margin). Forecast/invoices/
            // assistant each render nothing when not applicable, so this block
            // collapses cleanly for an established user with a healthy month.
            const StaggeredItem(index: 2, child: GettingStartedCard()),
            const StaggeredItem(index: 3, child: MonthForecastCard()),
            const StaggeredItem(index: 4, child: CreditCardsSection()),
            const StaggeredItem(index: 5, child: SmartAssistantBanner()),
            const SizedBox(height: AppSpacing.sm),

            // ── Este mês: visão rápida do ritmo de gastos + gráficos.
            const StaggeredItem(index: 6, child: PeriodSpendingCards()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 7, child: ChartsCarousel()),
            const SizedBox(height: AppSpacing.lg),

            // ── Orçamento: método e limites por categoria (colapsa em "ver mais").
            const StaggeredItem(index: 8, child: Method503020Section()),
            const StaggeredItem(index: 9, child: BudgetProgressSection()),
            const SizedBox(height: AppSpacing.md),

            // ── Extras.
            const StaggeredItem(index: 10, child: RemoveAdsCard()),
          ],
        ],
      ),
    );
  }
}

class _BalanceSection extends ConsumerWidget {
  const _BalanceSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return BalanceCard(
      remaining: ref.watch(remainingProvider),
      income: ref.watch(totalIncomeProvider),
      fixedBills: ref.watch(fixedBillsProvider),
      spent: ref.watch(totalSpentProvider),
      onEditSalary: () => showEditSalarySheet(context),
    );
  }
}
