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
import 'package:saldocerto/features/dashboard/presentation/widgets/safe_to_spend_card.dart';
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
            // ── Hero: the opinionated answer — how much can I spend TODAY without
            // breaking the month. It's the app's front door and matches the store
            // promise ("know how much you can spend today, without your bank").
            // Hidden (SizedBox.shrink) outside the current month or with no
            // income — then the balance panel below becomes the first card — and
            // it sits behind a reversible compile-time flag.
            if (kSafeToSpendToday) const StaggeredItem(index: 1, child: SafeToSpendCard()),

            // ── Status: the month's panel — how much came in, went out and is left.
            const StaggeredItem(index: 2, child: _BalanceSection()),
            const SizedBox(height: AppSpacing.md),

            // ── Needs attention: actionable items, from most urgent to nudges.
            // Activation checklist for new users; hides itself once complete or
            // dismissed (carries its own bottom margin). Forecast/invoices/
            // render nothing when not applicable, so this block
            // collapses cleanly for an established user with a healthy month.
            const StaggeredItem(index: 2, child: GettingStartedCard()),
            const StaggeredItem(index: 3, child: MonthForecastCard()),
            const StaggeredItem(index: 4, child: CreditCardsSection()),
            const SizedBox(height: AppSpacing.sm),

            // ── This month: a quick look at the spending pace + charts.
            const StaggeredItem(index: 6, child: PeriodSpendingCards()),
            const SizedBox(height: AppSpacing.lg),
            const StaggeredItem(index: 7, child: ChartsCarousel()),
            const SizedBox(height: AppSpacing.lg),

            // ── Budget: method and per-category limits (collapses behind "ver mais").
            const StaggeredItem(index: 8, child: Method503020Section()),
            const StaggeredItem(index: 9, child: BudgetProgressSection()),
            const SizedBox(height: AppSpacing.md),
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
