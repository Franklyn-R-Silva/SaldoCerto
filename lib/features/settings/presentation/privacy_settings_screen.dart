// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/privacy/privacy_provider.dart';
import '../../../l10n/app_localizations.dart';
import 'settings_widgets.dart';

/// Privacy sub-page: toggle hiding of balances and amounts across the app.
class PrivacySettingsScreen extends ConsumerWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final isPrivate = ref.watch(privacyProvider);
    final controller = ref.read(privacyProvider.notifier);

    return SettingsSubScreen(
      title: l10n.settingsPrivacySection,
      children: [
        SettingsGroupCard(
          children: [
            SettingsSwitchRow(
              value: isPrivate,
              icon: isPrivate
                  ? Icons.visibility_off_rounded
                  : Icons.visibility_rounded,
              title: l10n.settingsPrivacyMode,
              subtitle: l10n.settingsPrivacyModeDesc,
              onChanged: (_) => controller.toggle(),
            ),
          ],
        ),
      ],
    );
  }
}
