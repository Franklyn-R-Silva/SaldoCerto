// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../auth/presentation/password_reset.dart';
import '../../budget/presentation/categories_screen.dart';
import '../../budget/presentation/category_form_sheet.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../profile/data/profile_repository.dart';
import '../../recurring/presentation/recurring_controller.dart';
import '../../recurring/presentation/recurring_form_sheet.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../transactions/presentation/add_transaction_sheet.dart';
import '../../transactions/presentation/transactions_screen.dart';

/// The signed-in app shell: one Scaffold owning the drawer, app bar, bottom nav
/// and FAB, with the four tab bodies swapped in an IndexedStack. Keeping the
/// Scaffold here means the drawer overlays the bottom navigation too.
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
  static const _titles = ['Início', 'Lançamentos', 'Orçamento', 'Contas'];

  List<Widget> _actions() {
    switch (_index) {
      case 2:
        return [
          IconButton(
            tooltip: 'Nova categoria',
            icon: const Icon(Icons.add),
            onPressed: () => showCategoryFormSheet(context),
          ),
        ];
      case 3:
        return [
          IconButton(
            tooltip: 'Nova conta',
            icon: const Icon(Icons.add),
            onPressed: () => showRecurringFormSheet(context),
          ),
        ];
      default:
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    // Keep bill reminders in sync when the bills list changes.
    ref.listen(recurringControllerProvider, (_, next) {
      if (next.hasValue) {
        ref.read(notificationsEnabledProvider.notifier).rescheduleIfEnabled();
      }
    });

    // A password-recovery link opens the app → prompt for a new password.
    ref.listen(authStateChangesProvider, (_, next) {
      if (next.value?.event == AuthChangeEvent.passwordRecovery) {
        showUpdatePasswordSheet(context);
      }
    });

    final firstName =
        (ref.watch(profileProvider).asData?.value.fullName ?? '').split(' ').first;
    final title = _index == 0
        ? (firstName.isEmpty ? 'Olá' : 'Olá, $firstName')
        : _titles[_index];

    final showFab = _index == 0 || _index == 1;
    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(title: Text(title), actions: _actions()),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
                    begin: const Offset(0, 0.02), end: Offset.zero)
                .animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey(_index),
          child: _pages[_index],
        ),
      ),
      floatingActionButton: showFab
          ? FloatingActionButton.extended(
              onPressed: () => showAddTransactionSheet(context),
              icon: const Icon(Icons.add),
              label: const Text('Lançar'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Lançamentos',
          ),
          NavigationDestination(
            icon: Icon(Icons.pie_chart_outline),
            selectedIcon: Icon(Icons.pie_chart),
            label: 'Orçamento',
          ),
          NavigationDestination(
            icon: Icon(Icons.event_repeat_outlined),
            selectedIcon: Icon(Icons.event_repeat),
            label: 'Contas',
          ),
        ],
      ),
    );
  }
}
