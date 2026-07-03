// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:auto_size_text/auto_size_text.dart';

// Project imports:
import '../../../core/widgets/animations/animated_press_card.dart';

/// Shared building blocks for the Settings hub and its sub-screens. They keep
/// the rounded-card look consistent and use [AutoSizeText] so titles/subtitles
/// shrink gracefully instead of overflowing on small screens or long locales.

/// Uppercase, primary-tinted section label.
class SettingsSectionHeader extends StatelessWidget {
  const SettingsSectionHeader(this.title, {super.key});
  final String title;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.0,
        ),
      ),
    );
  }
}

/// Small rounded, tinted icon badge used as a tile leading widget.
class SettingsIconBadge extends StatelessWidget {
  const SettingsIconBadge(this.icon, {this.color, super.key});
  final IconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint = color ?? Theme.of(context).colorScheme.primary;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: tint, size: 20),
    );
  }
}

/// A single tappable/action tile in its own rounded card, with press feedback.
///
/// Provide [onTap] for a navigation/action row (a chevron is shown unless a
/// [trailing] widget is given). Set [danger] to tint it as destructive.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
    this.trailing,
    this.danger = false,
    this.iconColor,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;
  final Widget? trailing;
  final bool danger;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final tint = danger ? scheme.error : (iconColor ?? scheme.primary);

    final card = Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        leading: SettingsIconBadge(icon, color: tint),
        title: AutoSizeText(
          title,
          maxLines: 1,
          minFontSize: 12,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: danger ? scheme.error : null,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : AutoSizeText(
                subtitle!,
                maxLines: 2,
                minFontSize: 11,
                overflow: TextOverflow.ellipsis,
              ),
        trailing: trailing ??
            (onTap != null ? const Icon(Icons.chevron_right_rounded) : null),
      ),
    );

    if (onTap == null) return card;
    // Press feedback lives on the wrapper; the ListTile stays non-interactive
    // so only one tap handler is in the gesture arena.
    return AnimatedPressCard(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: card,
    );
  }
}

/// A rounded card that groups arbitrary rows (switches, pickers, dividers).
class SettingsGroupCard extends StatelessWidget {
  const SettingsGroupCard({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Column(children: children),
    );
  }
}

/// A switch row for use inside a [SettingsGroupCard].
class SettingsSwitchRow extends StatelessWidget {
  const SettingsSwitchRow({
    required this.title,
    required this.value,
    required this.onChanged,
    this.subtitle,
    this.icon,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final bool value;

  /// A `null` handler renders the switch disabled (greyed out).
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      value: value,
      onChanged: onChanged,
      secondary: icon == null ? null : SettingsIconBadge(icon!),
      title: AutoSizeText(
        title,
        maxLines: 1,
        minFontSize: 12,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      subtitle: subtitle == null
          ? null
          : AutoSizeText(
              subtitle!,
              maxLines: 2,
              minFontSize: 11,
              overflow: TextOverflow.ellipsis,
            ),
    );
  }
}

/// Standard scaffold for a settings sub-page: centered title + padded list.
class SettingsSubScreen extends StatelessWidget {
  const SettingsSubScreen({
    required this.title,
    required this.children,
    super.key,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title), centerTitle: true),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: children,
      ),
    );
  }
}
