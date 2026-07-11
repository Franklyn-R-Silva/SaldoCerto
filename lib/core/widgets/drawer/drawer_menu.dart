// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../features/about/presentation/about_screen.dart';
import '../../../features/accounts/presentation/accounts_screen.dart';
import '../../../features/assistant/presentation/assistant_screen.dart';
import '../../../features/calendar/presentation/calendar_screen.dart';
import '../../../features/goals/presentation/goals_screen.dart';
import '../../../features/help/presentation/help_screen.dart';
import '../../../features/home/presentation/page_tutorial.dart';
import '../../../features/home/presentation/tutorial_provider.dart';
import '../../../features/insights/presentation/insights_controller.dart';
import '../../../features/insights/presentation/insights_screen.dart';
import '../../../features/profile/presentation/profile_screen.dart';
import '../../../features/reports/presentation/annual_recap_screen.dart';
import '../../../features/reports/presentation/category_trend_screen.dart';
import '../../../features/reports/presentation/reports_screen.dart';
import '../../../features/reports/presentation/tag_report_screen.dart';
import '../../../features/settings/presentation/plans_screen.dart';
import '../../../features/settings/presentation/settings_screen.dart';
import '../../support/bug_report.dart';
import 'drawer_model.dart';

/// Closes the drawer, then pushes [page]. Mirrors the old `AppDrawer._open`.
void _open(BuildContext context, Widget page) {
  Navigator.pop(context);
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Wraps a screen with its page tutorial (same as the old drawer did for the
/// wallets/goals/reports destinations).
Widget _withTour(String tourId, Widget child) => PageTutorial(
      id: tourId,
      contentBuilder: (l10n) => tutorialContentFor(tourId, l10n)!,
      child: child,
    );

/// The declarative drawer content: sections, links and expandable groups. Kept
/// separate from the UI so the layout (rail vs. expanded, search, flyouts) stays
/// generic and the destinations live in one readable list.
List<DrawerEntry> buildDrawerSections(
    BuildContext context, WidgetRef ref, AppLocalizations l10n) {
  // Real badge: number of on-screen "warning" insights (over-budget, atypical
  // spend, expenses over income…). 0 hides the badge.
  final warnings = ref
      .watch(insightsControllerProvider)
      .where((i) => i.severity == InsightSeverity.warning)
      .length;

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
          onOpen: (c) =>
              _open(c, _withTour(TourIds.reports, const ReportsScreen())),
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
