// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/theme_mode_provider.dart';
import '../../../l10n/app_localizations.dart';
import 'settings_widgets.dart';

/// Appearance sub-page: choose the light/dark/system theme.
class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final controller = ref.read(themeModeProvider.notifier);

    return SettingsSubScreen(
      title: l10n.settingsAppearanceSection,
      children: [
        SettingsGroupCard(
          children: [
            RadioGroup<ThemeMode>(
              groupValue: mode,
              onChanged: (m) {
                if (m != null) controller.setMode(m);
              },
              child: Column(
                children: [
                  _ThemeTile(
                      mode: ThemeMode.system, label: l10n.settingsThemeSystem),
                  const Divider(height: 1),
                  _ThemeTile(
                      mode: ThemeMode.light, label: l10n.settingsThemeLight),
                  const Divider(height: 1),
                  _ThemeTile(
                      mode: ThemeMode.dark, label: l10n.settingsThemeDark),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ThemeTile extends StatelessWidget {
  const _ThemeTile({required this.mode, required this.label});
  final ThemeMode mode;
  final String label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<ThemeMode>(
      value: mode,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}
