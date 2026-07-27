// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:saldocerto/features/assistant/presentation/screens/assistant_screen.dart';
import 'package:saldocerto/features/budget/presentation/screens/categories_screen.dart';
import 'package:saldocerto/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:saldocerto/features/goals/presentation/screens/goals_screen.dart';
import 'package:saldocerto/features/insights/presentation/screens/insights_screen.dart';
import 'package:saldocerto/features/profile/presentation/screens/profile_screen.dart';
import 'package:saldocerto/features/recurring/presentation/screens/recurring_screen.dart';
import 'package:saldocerto/features/reports/presentation/screens/reports_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/plans_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/settings_screen.dart';
import 'package:saldocerto/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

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
        open: (context) => Navigator.of(context).popUntil((route) => route.isFirst),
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
      return (label: l10n.helpOpenScreen(l10n.homeTabBills), open: (context) => push(context, const RecurringScreen()));
    case 'wallets':
      return (label: l10n.helpOpenScreen(l10n.drawerWallets), open: (context) => push(context, const AccountsScreen()));
    case 'goals':
      return (
        label: l10n.helpOpenScreen(l10n.drawerSavingsGoals),
        open: (context) => push(context, const GoalsScreen()),
      );
    case 'reports':
      return (label: l10n.helpOpenScreen(l10n.drawerReports), open: (context) => push(context, const ReportsScreen()));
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
      return (label: l10n.helpOpenScreen(l10n.settingsPlans), open: (context) => push(context, const PlansScreen()));
    case 'settings':
      return (
        label: l10n.helpOpenScreen(l10n.drawerSettings),
        open: (context) => push(context, const SettingsScreen()),
      );
    case 'profile':
      return (label: l10n.helpOpenScreen(l10n.drawerProfile), open: (context) => push(context, const ProfileScreen()));
    case 'help':
    default:
      return null;
  }
}
