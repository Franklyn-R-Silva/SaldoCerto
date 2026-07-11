// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../features/about/presentation/about_screen.dart';
import '../../features/accounts/presentation/accounts_screen.dart';
import '../../features/assistant/presentation/assistant_screen.dart';
import '../../features/auth/presentation/auth_controller.dart';
import '../../features/calendar/presentation/calendar_screen.dart';
import '../../features/goals/presentation/goals_screen.dart';
import '../../features/help/presentation/help_screen.dart';
import '../../features/home/presentation/page_tutorial.dart';
import '../../features/home/presentation/tutorial_provider.dart';
import '../../features/insights/presentation/insights_screen.dart';
import '../../features/profile/data/profile_repository.dart';
import '../../features/profile/presentation/edit_name_dialog.dart';
import '../../features/profile/presentation/profile_screen.dart';
import '../../features/reports/presentation/reports_screen.dart';
import '../../features/settings/presentation/plans_screen.dart';
import '../../features/settings/presentation/settings_screen.dart';
import '../supabase/supabase_providers.dart';
import '../support/bug_report.dart';
import '../version/app_version.dart';
import 'animations/animated_press_card.dart';
import 'animations/staggered_item.dart';
import 'user_avatar.dart';

/// App navigation drawer (hamburger menu) with the secondary pages.
class AppDrawer extends ConsumerWidget {
  const AppDrawer({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.pop(context); // close the drawer first
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final name = ref.watch(profileProvider).asData?.value.fullName ?? '';
    final email = ref.watch(currentUserProvider)?.email ?? '';
    final version = ref.watch(appVersionProvider).asData?.value ?? '';

    return Drawer(
      child: Column(
        children: [
          // Gradient header with an initials avatar.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 56, 20, 20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  scheme.primary,
                  Color.lerp(scheme.primary, scheme.tertiary, 0.4)!,
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: scheme.primary.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Hero(
                  tag: 'user_profile_avatar',
                  child: UserAvatar(
                    radius: 30,
                    showBorder: true,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name.isEmpty ? 'SaldoCerto' : name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: scheme.onPrimary,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    IconButton(
                      icon: Icon(Icons.edit_outlined,
                          size: 18, color: scheme.onPrimary),
                      tooltip: l10n.editNameTitle,
                      visualDensity: VisualDensity.compact,
                      onPressed: () => showEditNameDialog(context,
                          currentName: name),
                    ),
                  ],
                ),
                if (email.isNotEmpty)
                  Text(
                    email,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: scheme.onPrimary.withValues(alpha: 0.85),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                StaggeredItem(
                  index: 0,
                  child: _SectionLabel(l10n.drawerSectionAccount),
                ),
                StaggeredItem(
                  index: 1,
                  child: _DrawerItem(
                    icon: Icons.person_outline_rounded,
                    label: l10n.drawerProfile,
                    onTap: () => _open(context, const ProfileScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 2,
                  child: _DrawerItem(
                    icon: Icons.account_balance_wallet_outlined,
                    label: l10n.drawerWallets,
                    onTap: () => _open(
                      context,
                      PageTutorial(
                        id: TourIds.wallets,
                        contentBuilder: (l10n) =>
                            tutorialContentFor(TourIds.wallets, l10n)!,
                        child: const AccountsScreen(),
                      ),
                    ),
                  ),
                ),
                StaggeredItem(
                  index: 3,
                  child: _DrawerItem(
                    icon: Icons.savings_outlined,
                    label: l10n.drawerSavingsGoals,
                    onTap: () => _open(
                      context,
                      PageTutorial(
                        id: TourIds.goals,
                        contentBuilder: (l10n) =>
                            tutorialContentFor(TourIds.goals, l10n)!,
                        child: const GoalsScreen(),
                      ),
                    ),
                  ),
                ),
                StaggeredItem(
                  index: 4,
                  child: _SectionLabel(l10n.drawerSectionAnalysis),
                ),
                StaggeredItem(
                  index: 5,
                  child: _DrawerItem(
                    icon: Icons.bar_chart_rounded,
                    label: l10n.drawerReports,
                    onTap: () => _open(
                      context,
                      PageTutorial(
                        id: TourIds.reports,
                        contentBuilder: (l10n) =>
                            tutorialContentFor(TourIds.reports, l10n)!,
                        child: const ReportsScreen(),
                      ),
                    ),
                  ),
                ),
                StaggeredItem(
                  index: 6,
                  child: _DrawerItem(
                    icon: Icons.calendar_month_rounded,
                    label: l10n.drawerCalendar,
                    onTap: () => _open(context, const CalendarScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 7,
                  child: _DrawerItem(
                    icon: Icons.auto_awesome_rounded,
                    label: l10n.drawerInsights,
                    onTap: () => _open(context, const InsightsScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 8,
                  child: _DrawerItem(
                    icon: Icons.forum_outlined,
                    label: l10n.drawerAssistant,
                    onTap: () => _open(context, const AssistantScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 9,
                  child: _SectionLabel(l10n.drawerSectionApp),
                ),
                StaggeredItem(
                  index: 9,
                  child: _DrawerItem(
                    icon: Icons.workspace_premium_outlined,
                    label: l10n.settingsPlans,
                    onTap: () => _open(context, const PlansScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 10,
                  child: _DrawerItem(
                    icon: Icons.settings_outlined,
                    label: l10n.drawerSettings,
                    onTap: () => _open(context, const SettingsScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 11,
                  child: _DrawerItem(
                    icon: Icons.help_outline_rounded,
                    label: l10n.helpTitle,
                    onTap: () => _open(context, const HelpScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 12,
                  child: _DrawerItem(
                    icon: Icons.info_outline_rounded,
                    label: l10n.drawerAbout,
                    onTap: () => _open(context, const AboutScreen()),
                  ),
                ),
                StaggeredItem(
                  index: 13,
                  child: _DrawerItem(
                    icon: Icons.bug_report_outlined,
                    label: l10n.reportProblem,
                    onTap: () async {
                      Navigator.pop(context);
                      await reportBug();
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          StaggeredItem(
            index: 13,
            child: _DrawerItem(
              icon: Icons.logout_rounded,
              label: l10n.drawerLogout,
              danger: true,
              onTap: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogCtx) => AlertDialog(
                    title: Text(l10n.drawerLogoutTitle),
                    content: Text(l10n.drawerLogoutBody),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogCtx, false),
                        child: Text(l10n.commonCancel),
                      ),
                      FilledButton(
                        onPressed: () => Navigator.pop(dialogCtx, true),
                        child: Text(l10n.drawerLogout),
                      ),
                    ],
                  ),
                );
                if (confirmed != true) return;
                if (context.mounted) Navigator.pop(context); // close drawer
                await ref.read(authControllerProvider.notifier).signOut();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 4),
            child: Text(
              version.isEmpty ? 'SaldoCerto' : 'SaldoCerto $version',
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.danger = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = danger ? scheme.error : scheme.primary;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: AnimatedPressCard(
        onTap: onTap,
        borderRadius: const BorderRadius.all(Radius.circular(14)),
        child: ListTile(
          leading: Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: tint),
          ),
          title: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: danger ? scheme.error : null,
            ),
          ),
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
          ),
          onTap: onTap,
        ),
      ),
    );
  }
}
