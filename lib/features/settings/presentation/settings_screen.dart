// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/purchases/premium_controller.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../l10n/app_localizations.dart';
import '../../help/presentation/help_screen.dart';
import 'account_settings_screen.dart';
import 'appearance_settings_screen.dart';
import 'notification_settings_screen.dart';
import 'privacy_settings_screen.dart';
import 'plans_screen.dart';
import 'region_settings_screen.dart';
import 'settings_widgets.dart';

/// Settings hub: a compact menu of tiles, each opening a focused sub-page.
/// This keeps the top level scannable instead of one very long scroll.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  void _open(BuildContext context, Widget page) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final plan = ref.watch(planProvider);

    final entries = <({
      IconData icon,
      String title,
      String subtitle,
      VoidCallback onTap,
    })>[
      (
        icon: Icons.workspace_premium_outlined,
        title: l10n.settingsPlans,
        subtitle: switch (plan) {
          PlanTier.pro => l10n.planProTitle,
          PlanTier.noAds => l10n.planNoAdsTitle,
          PlanTier.free => l10n.settingsPlansDesc,
        },
        onTap: () => _open(context, const PlansScreen()),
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
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        centerTitle: true,
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: entries.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (context, i) {
          final e = entries[i];
          return StaggeredItem(
            index: i,
            child: SettingsTile(
              icon: e.icon,
              title: e.title,
              subtitle: e.subtitle,
              onTap: e.onTap,
            ),
          );
        },
      ),
    );
  }
}
