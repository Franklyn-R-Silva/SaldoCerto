// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../auth/presentation/password_reset.dart';
import '../../budget/presentation/categories_screen.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../recurring/presentation/recurring_controller.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../transactions/presentation/add_transaction_sheet.dart';
import '../../transactions/presentation/transactions_screen.dart';

/// The signed-in app shell: four tabs plus a FAB to add an expense.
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

    // FAB only makes sense on the dashboard and transactions tabs.
    final showFab = _index == 0 || _index == 1;
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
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
