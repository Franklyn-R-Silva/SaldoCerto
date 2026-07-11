// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../accounts/presentation/accounts_screen.dart';
import '../../assistant/presentation/assistant_screen.dart';
import '../../budget/presentation/categories_screen.dart';
import '../../calendar/presentation/calendar_screen.dart';
import '../../goals/presentation/goals_screen.dart';
import '../../insights/presentation/insights_screen.dart';
import '../../profile/presentation/profile_screen.dart';
import '../../recurring/presentation/recurring_screen.dart';
import '../../reports/presentation/reports_screen.dart';
import '../../settings/presentation/plans_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../transactions/presentation/transactions_screen.dart';

/// A destination the help AI can send the user to: a localized [label] for the
/// "open" button and an [open] callback that navigates there.
typedef HelpDestination = ({String label, void Function(BuildContext) open});

/// Maps a screen id returned by the `help` Edge Function to a navigable
/// destination, or null when the id is unknown or is the current Help screen
/// itself (no point offering a button back to where the user already is).
///
/// The ids MUST match the allowlist in `supabase/functions/help/index.ts`.
HelpDestination? helpDestinationFor(String id, AppLocalizations l10n) {
  void push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  switch (id) {
    case 'dashboard':
      // The dashboard is the app shell (the first route); just go back to it.
      return (
        label: l10n.helpOpenScreen(l10n.homeTabDashboard),
        open: (context) =>
            Navigator.of(context).popUntil((route) => route.isFirst),
      );
    case 'transactions':
      return (
        label: l10n.helpOpenScreen(l10n.homeTabTransactions),
        open: (context) => push(context, const TransactionsScreen()),
      );
    case 'budget':
      return (
        label: l10n.helpOpenScreen(l10n.homeTabBudget),
        open: (context) => push(context, const CategoriesScreen()),
      );
    case 'recurring':
      return (
        label: l10n.helpOpenScreen(l10n.homeTabBills),
        open: (context) => push(context, const RecurringScreen()),
      );
    case 'wallets':
      return (
        label: l10n.helpOpenScreen(l10n.drawerWallets),
        open: (context) => push(context, const AccountsScreen()),
      );
    case 'goals':
      return (
        label: l10n.helpOpenScreen(l10n.drawerSavingsGoals),
        open: (context) => push(context, const GoalsScreen()),
      );
    case 'reports':
      return (
        label: l10n.helpOpenScreen(l10n.drawerReports),
        open: (context) => push(context, const ReportsScreen()),
      );
    case 'calendar':
      return (
        label: l10n.helpOpenScreen(l10n.drawerCalendar),
        open: (context) => push(context, const CalendarScreen()),
      );
    case 'insights':
      return (
        label: l10n.helpOpenScreen(l10n.drawerInsights),
        open: (context) => push(context, const InsightsScreen()),
      );
    case 'assistant':
      return (
        label: l10n.helpOpenScreen(l10n.drawerAssistant),
        open: (context) => push(context, const AssistantScreen()),
      );
    case 'plans':
      return (
        label: l10n.helpOpenScreen(l10n.settingsPlans),
        open: (context) => push(context, const PlansScreen()),
      );
    case 'settings':
      return (
        label: l10n.helpOpenScreen(l10n.drawerSettings),
        open: (context) => push(context, const SettingsScreen()),
      );
    case 'profile':
      return (
        label: l10n.helpOpenScreen(l10n.drawerProfile),
        open: (context) => push(context, const ProfileScreen()),
      );
    case 'help':
    default:
      return null;
  }
}
