// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../../profile/data/profile_repository.dart';
import '../../profile/presentation/edit_salary_sheet.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../recurring/presentation/recurring_controller.dart';
import '../../transactions/presentation/transactions_controller.dart';
import 'dashboard_providers.dart';
import 'widgets/balance_card.dart';
import 'widgets/budget_progress_section.dart';
import 'widgets/charts_carousel.dart';
import 'widgets/credit_cards_section.dart';
import 'widgets/getting_started_card.dart';
import 'widgets/method_503020_section.dart';
import 'widgets/month_forecast_card.dart';
import 'widgets/period_spending_cards.dart';
import 'widgets/remove_ads_card.dart';
import 'widgets/smart_assistant_banner.dart';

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
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
        children: [
          const StaggeredItem(index: 0, child: MonthSwitcher()),
          const SizedBox(height: AppSpacing.sm),
          if (txsAsync.isLoading && !txsAsync.hasValue)
            const LoadingView(showMonthBar: false)
          else ...[
            const StaggeredItem(index: 1, child: _BalanceSection()),
            const SizedBox(height: AppSpacing.md),
            // Activation checklist for new users; hides itself once complete or
            // dismissed (carries its own bottom margin, so no spacer here).
            const StaggeredItem(index: 2, child: GettingStartedCard()),
            const StaggeredItem(index: 3, child: SmartAssistantBanner()),
            const SizedBox(height: AppSpacing.sm),
            const StaggeredItem(index: 4, child: PeriodSpendingCards()),
            const StaggeredItem(index: 5, child: MonthForecastCard()),
            const StaggeredItem(index: 5, child: CreditCardsSection()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 6, child: ChartsCarousel()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 7, child: Method503020Section()),
            const StaggeredItem(index: 8, child: BudgetProgressSection()),
            const SizedBox(height: AppSpacing.md),
            const StaggeredItem(index: 9, child: RemoveAdsCard()),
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
