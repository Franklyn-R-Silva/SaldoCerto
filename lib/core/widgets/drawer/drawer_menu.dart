// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/support/bug_report.dart';
import 'package:saldocerto/core/widgets/drawer/drawer_model.dart';
import 'package:saldocerto/features/about/presentation/screens/about_screen.dart';
import 'package:saldocerto/features/accounts/presentation/screens/accounts_screen.dart';
import 'package:saldocerto/features/assistant/presentation/screens/assistant_screen.dart';
import 'package:saldocerto/features/calculators/presentation/screens/calculators_screen.dart';
import 'package:saldocerto/features/calendar/presentation/screens/calendar_screen.dart';
import 'package:saldocerto/features/goals/presentation/screens/goals_screen.dart';
import 'package:saldocerto/features/help/presentation/screens/help_screen.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/home/presentation/widgets/page_tutorial.dart';
import 'package:saldocerto/features/insights/application/insights_controller.dart';
import 'package:saldocerto/features/insights/presentation/screens/insights_screen.dart';
import 'package:saldocerto/features/profile/presentation/screens/profile_screen.dart';
import 'package:saldocerto/features/reports/presentation/screens/annual_recap_screen.dart';
import 'package:saldocerto/features/reports/presentation/screens/category_trend_screen.dart';
import 'package:saldocerto/features/reports/presentation/screens/reports_screen.dart';
import 'package:saldocerto/features/reports/presentation/screens/tag_report_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/plans_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/settings_screen.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Closes the drawer, then pushes [page]. Mirrors the old `AppDrawer._open`.
void _open(BuildContext context, Widget page) {
  Navigator.pop(context);
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Wraps a screen with its page tutorial (same as the old drawer did for the
/// wallets/goals/reports destinations).
Widget _withTour(String tourId, Widget child) =>
    PageTutorial(id: tourId, contentBuilder: (l10n) => tutorialContentFor(tourId, l10n)!, child: child);

/// The declarative drawer content: sections, links and expandable groups. Kept
/// separate from the UI so the layout (rail vs. expanded, search, flyouts) stays
/// generic and the destinations live in one readable list.
List<DrawerEntry> buildDrawerSections(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
  // Real badge: number of on-screen "warning" insights (over-budget, atypical
  // spend, expenses over income…). 0 hides the badge.
  final warnings = ref.watch(insightsControllerProvider).where((i) => i.severity == InsightSeverity.warning).length;

  return [
    DrawerSection(l10n.drawerSectionAccount),
    DrawerLink(
      id: 'profile',
      icon: Icons.person_outline_rounded,
      label: l10n.drawerProfile,
      onOpen: (c) => _open(c, const ProfileScreen()),
    ),
    DrawerLink(
      id: 'wallets',
      icon: Icons.account_balance_wallet_outlined,
      label: l10n.drawerWallets,
      onOpen: (c) => _open(c, _withTour(TourIds.wallets, const AccountsScreen())),
    ),
    DrawerLink(
      id: 'goals',
      icon: Icons.savings_outlined,
      label: l10n.drawerSavingsGoals,
      onOpen: (c) => _open(c, _withTour(TourIds.goals, const GoalsScreen())),
    ),
    DrawerSection(l10n.drawerSectionAnalysis),
    DrawerGroup(
      id: 'reports',
      icon: Icons.bar_chart_rounded,
      label: l10n.drawerReports,
      children: [
        DrawerLink(
          id: 'reports_overview',
          icon: Icons.insights_rounded,
          label: l10n.drawerReportsOverview,
          onOpen: (c) => _open(c, _withTour(TourIds.reports, const ReportsScreen())),
        ),
        DrawerLink(
          id: 'reports_trend',
          icon: Icons.show_chart_rounded,
          label: l10n.categoryTrendTitle,
          onOpen: (c) => _open(c, const CategoryTrendScreen()),
        ),
        DrawerLink(
          id: 'reports_recap',
          icon: Icons.calendar_month_outlined,
          label: l10n.annualRecapTitle,
          onOpen: (c) => _open(c, const AnnualRecapScreen()),
        ),
        DrawerLink(
          id: 'reports_tags',
          icon: Icons.sell_outlined,
          label: l10n.tagReportTitle,
          onOpen: (c) => _open(c, const TagReportScreen()),
        ),
      ],
    ),
    DrawerLink(
      id: 'calendar',
      icon: Icons.calendar_month_rounded,
      label: l10n.drawerCalendar,
      onOpen: (c) => _open(c, const CalendarScreen()),
    ),
    DrawerLink(
      id: 'insights',
      icon: Icons.auto_awesome_rounded,
      label: l10n.drawerInsights,
      badge: warnings > 0 ? DrawerBadge.count(warnings) : null,
      onOpen: (c) => _open(c, const InsightsScreen()),
    ),
    DrawerLink(
      id: 'assistant',
      icon: Icons.forum_outlined,
      label: l10n.drawerAssistant,
      onOpen: (c) => _open(c, const AssistantScreen()),
    ),
    DrawerSection(l10n.drawerSectionTools),
    DrawerLink(
      id: 'calculators',
      icon: Icons.calculate_outlined,
      label: l10n.drawerCalculators,
      onOpen: (c) => _open(c, const CalculatorsScreen()),
    ),
    DrawerSection(l10n.drawerSectionApp),
    DrawerLink(
      id: 'plans',
      icon: Icons.workspace_premium_outlined,
      label: l10n.settingsPlans,
      onOpen: (c) => _open(c, const PlansScreen()),
    ),
    DrawerLink(
      id: 'settings',
      icon: Icons.settings_outlined,
      label: l10n.drawerSettings,
      onOpen: (c) => _open(c, const SettingsScreen()),
    ),
    DrawerLink(
      id: 'help',
      icon: Icons.help_outline_rounded,
      label: l10n.helpTitle,
      onOpen: (c) => _open(c, const HelpScreen()),
    ),
    DrawerLink(
      id: 'about',
      icon: Icons.info_outline_rounded,
      label: l10n.drawerAbout,
      onOpen: (c) => _open(c, const AboutScreen()),
    ),
    DrawerLink(
      id: 'report_bug',
      icon: Icons.bug_report_outlined,
      label: l10n.reportProblem,
      onOpen: (c) {
        Navigator.pop(c);
        reportBug();
      },
    ),
  ];
}
