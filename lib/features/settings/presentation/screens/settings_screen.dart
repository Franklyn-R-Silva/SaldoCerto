// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/purchases/premium_controller.dart';
import 'package:saldocerto/core/widgets/animations/staggered_item.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/help/presentation/screens/help_screen.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/settings/presentation/screens/account_settings_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/data_management_settings_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/notification_settings_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/premium_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/privacy_settings_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/region_settings_screen.dart';
import 'package:saldocerto/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Settings hub: a compact menu of tiles, each opening a focused sub-page.
/// This keeps the top level scannable instead of one very long scroll.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plan = ref.watch(planProvider);
    final uses503020 = ref.watch(profileProvider).asData?.value.uses503020 ?? false;

    final entries = <({IconData icon, String title, String subtitle, VoidCallback onTap})>[
      (
        icon: Icons.workspace_premium_outlined,
        title: l10n.settingsPlans,
        subtitle: switch (plan) {
          PlanTier.pro => l10n.planProTitle,
          PlanTier.noAds => l10n.planNoAdsTitle,
          PlanTier.free => l10n.settingsPlansDesc,
        },
        onTap: () => _open(context, const PremiumScreen()),
      ),
      (
        icon: Icons.palette_outlined,
        title: l10n.settingsAppearanceSection,
        subtitle: l10n.settingsAppearanceDesc,
        onTap: () => _open(context, const AppearanceSettingsScreen()),
      ),
      (
        icon: Icons.notifications_outlined,
        title: l10n.settingsNotificationsSection,
        subtitle: l10n.settingsNotificationsDesc,
        onTap: () => _open(context, const NotificationSettingsScreen()),
      ),
      (
        icon: Icons.public_rounded,
        title: l10n.settingsRegionTitle,
        subtitle: l10n.settingsRegionDesc,
        onTap: () => _open(context, const RegionSettingsScreen()),
      ),
      (
        icon: Icons.visibility_off_outlined,
        title: l10n.settingsPrivacySection,
        subtitle: l10n.settingsPrivacySectionDesc,
        onTap: () => _open(context, const PrivacySettingsScreen()),
      ),
      (
        icon: Icons.help_outline_rounded,
        title: l10n.settingsHelpSection,
        subtitle: l10n.settingsHelpDesc,
        onTap: () => _open(context, const HelpScreen()),
      ),
      (
        icon: Icons.person_outline_rounded,
        title: l10n.settingsAccountSection,
        subtitle: l10n.settingsAccountDesc,
        onTap: () => _open(context, const AccountSettingsScreen()),
      ),
      (
        icon: Icons.backup_outlined,
        title: l10n.dataManagementTitle,
        subtitle: l10n.dataManagementDesc,
        onTap: () => _open(context, const DataManagementSettingsScreen()),
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SettingsGroupCard(
            children: [
              SettingsSwitchRow(
                value: uses503020,
                icon: Icons.pie_chart_outline_rounded,
                title: l10n.method503020Toggle,
                subtitle: l10n.method503020ToggleDesc,
                onChanged: (v) async {
                  if (v) {
                    await ref.read(categoriesControllerProvider.notifier).assignBucketsByHeuristic();
                  }
                  await ref.read(profileRepositoryProvider).setBudgetMethod(v ? 'm503020' : 'none');
                  ref.invalidate(profileProvider);
                },
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (var i = 0; i < entries.length; i++) ...[
            StaggeredItem(
              index: i,
              child: SettingsTile(
                icon: entries[i].icon,
                title: entries[i].title,
                subtitle: entries[i].subtitle,
                onTap: entries[i].onTap,
              ),
            ),
            if (i < entries.length - 1) const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}
