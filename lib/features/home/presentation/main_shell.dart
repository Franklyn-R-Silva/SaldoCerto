// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../core/notifications/notification_service.dart';
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../budget/presentation/categories_screen.dart';
import '../../budget/presentation/category_form_sheet.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../profile/data/profile_repository.dart';
import '../../recurring/presentation/recurring_controller.dart';
import '../../recurring/presentation/recurring_form_sheet.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../search/presentation/search_screen.dart';
import '../../transactions/presentation/add_transaction_sheet.dart';
import '../../transactions/presentation/transactions_screen.dart';

/// The signed-in app shell: one Scaffold owning the drawer, app bar, bottom nav
/// and FAB, with the four tab bodies swapped in an AnimatedSwitcher.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  int _index = 0;

  static const _pages = [
    DashboardScreen(),
    TransactionsScreen(),
    CategoriesScreen(),
    RecurringScreen(),
  ];
  List<Widget> _actions() {
    final l10n = AppLocalizations.of(context);
    switch (_index) {
      case 0:
        return [
          Consumer(
            builder: (context, ref, _) {
              final isPrivate = ref.watch(privacyProvider);
              return AnimatedPressCard(
                child: IconButton(
                  tooltip:
                      isPrivate ? l10n.homeShowValues : l10n.homeHideValues,
                  icon: Icon(isPrivate
                      ? Icons.visibility_off_rounded
                      : Icons.visibility_rounded),
                  onPressed: () =>
                      ref.read(privacyProvider.notifier).toggle(),
                ),
              );
            },
          ),
        ];
      case 1:
        return [
          AnimatedPressCard(
            child: IconButton(
              tooltip: l10n.homeSearchTooltip,
              icon: const Icon(Icons.search_rounded),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const SearchScreen()),
              ),
            ),
          ),
        ];
      case 2:
        return [
          AnimatedPressCard(
            child: IconButton(
              tooltip: l10n.homeNewCategory,
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () => showCategoryFormSheet(context),
            ),
          ),
        ];
      case 3:
        return [
          AnimatedPressCard(
            child: IconButton(
              tooltip: l10n.homeNewBill,
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () => showRecurringFormSheet(context),
            ),
          ),
        ];
      default:
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(recurringControllerProvider, (_, next) {
      if (next.hasValue) {
        ref.read(notificationPreferencesProvider.notifier).rescheduleIfEnabled();
      }
    });

    // Fire an immediate alert when a category newly crosses over its budget
    // (only for the current month, and only on the under→over transition).
    ref.listen(categorySpendProvider, (prev, next) {
      final prefs = ref.read(notificationPreferencesProvider);
      if (!prefs.enabled || !prefs.budgetAlertsEnabled) return;
      if (prev == null || !ref.read(isCurrentMonthProvider)) return;
      final wasOver = {
        for (final c in prev)
          if (c.overBudget) c.category.id,
      };
      for (final c in next) {
        if (c.overBudget && !wasOver.contains(c.category.id)) {
          unawaited(NotificationService.instance.showBudgetAlert(
            l10n: AppLocalizations.of(context),
            categoryName: c.category.name,
            spent: c.spent,
            limit: c.limit,
          ));
        }
      }
    });

    final l10n = AppLocalizations.of(context);
    final titles = [
      l10n.homeTabDashboard,
      l10n.homeTabTransactions,
      l10n.homeTabBudget,
      l10n.homeTabBills,
    ];

    final firstName =
        (ref.watch(profileProvider).asData?.value.fullName ?? '').split(' ').first;
    final title = _index == 0
        ? (firstName.isEmpty ? l10n.homeGreetingEmpty : l10n.homeGreeting(firstName))
        : titles[_index];
    // Screen readers announce the clean text (no decorative emoji).
    final titleSemantics = _index == 0 && firstName.isNotEmpty
        ? l10n.homeGreetingA11y(firstName)
        : title;

    final showFab = _index == 0 || _index == 1;

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: Text(title,
            semanticsLabel: titleSemantics,
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: _actions(),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(0, 0.03), end: Offset.zero)
                .animate(CurvedAnimation(
                    parent: animation, curve: Curves.easeOutCubic)),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey(_index),
          child: _pages[_index],
        ),
      ),
      floatingActionButton: showFab
          ? AnimatedPressCard(
              borderRadius: BorderRadius.circular(20),
              child: FloatingActionButton.extended(
                onPressed: () => showAddTransactionSheet(context),
                icon: const Icon(Icons.add_rounded, size: 22),
                label: Text(l10n.homeFabAdd,
                    style: const TextStyle(fontWeight: FontWeight.w700)),
              ),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard_rounded),
            label: l10n.homeTabDashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long_rounded),
            label: l10n.homeTabTransactions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.pie_chart_outline_rounded),
            selectedIcon: const Icon(Icons.pie_chart_rounded),
            label: l10n.homeTabBudget,
          ),
          NavigationDestination(
            icon: const Icon(Icons.event_repeat_outlined),
            selectedIcon: const Icon(Icons.event_repeat_rounded),
            label: l10n.homeTabBills,
          ),
        ],
      ),
    );
  }
}
