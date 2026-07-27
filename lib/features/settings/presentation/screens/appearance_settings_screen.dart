// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/accent_color_provider.dart';
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/app/theme/theme_mode_provider.dart';
import 'package:saldocerto/core/purchases/premium_controller.dart';
import 'package:saldocerto/features/settings/presentation/screens/plans_screen.dart';
import 'package:saldocerto/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Appearance sub-page: choose the light/dark/system theme, and (Pro) the
/// app's accent color.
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
                  _ThemeTile(mode: ThemeMode.system, label: l10n.settingsThemeSystem),
                  const Divider(height: 1),
                  _ThemeTile(mode: ThemeMode.light, label: l10n.settingsThemeLight),
                  const Divider(height: 1),
                  _ThemeTile(mode: ThemeMode.dark, label: l10n.settingsThemeDark),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        const _AccentColorCard(),
      ],
    );
  }
}

/// Accent-color picker — a Pro feature. Free users see it locked; tapping opens
/// the plans page.
class _AccentColorCard extends ConsumerWidget {
  const _AccentColorCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isPro = ref.watch(isProProvider);
    final selected = ref.watch(accentColorProvider);

    void onTapColor(Color color) {
      if (isPro) {
        ref.read(accentColorProvider.notifier).setColor(color);
      } else {
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PlansScreen()));
      }
    }

    return SettingsGroupCard(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    l10n.settingsAccentColor,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(width: 8),
                  if (!isPro)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFC9A227).withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(AppRadii.xl),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.lock_rounded, size: 12, color: Color(0xFFC9A227)),
                          const SizedBox(width: 3),
                          Text(
                            l10n.settingsProBadge,
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: const Color(0xFFB8860B),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 2),
              Text(
                l10n.settingsAccentColorDesc,
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final value in kAccentColors)
                    _Swatch(
                      color: Color(value),
                      selected: selected.toARGB32() == value,
                      locked: !isPro,
                      onTap: () => onTapColor(Color(value)),
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.selected, required this.locked, required this.onTap});

  final Color color;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkResponse(
      onTap: onTap,
      radius: 28,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(color: selected ? scheme.onSurface : Colors.transparent, width: 2.5),
        ),
        child: selected
            ? const Icon(Icons.check_rounded, color: Colors.white, size: 20)
            : (locked ? Icon(Icons.lock_rounded, color: Colors.white.withValues(alpha: 0.9), size: 16) : null),
      ),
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
