// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/locale_provider.dart';
import '../../../app/theme/theme_mode_provider.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/currency.dart';
import '../../../core/formatting/currency_provider.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../l10n/app_localizations.dart';
import '../../auth/data/auth_repository.dart';
import '../../auth/presentation/password_reset.dart';
import '../../help/presentation/help_screen.dart';
import '../../home/presentation/tutorial_provider.dart';

/// Localized picker label for a currency, e.g. "Real (R$)" / "US Dollar (US$)".
String _currencyLabel(AppLocalizations l10n, AppCurrency c) {
  final name = switch (c.code) {
    'USD' => l10n.currencyDollarName,
    'EUR' => l10n.currencyEuroName,
    'GBP' => l10n.currencyPoundName,
    _ => l10n.currencyRealName,
  };
  return '$name (${c.symbol})';
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final mode = ref.watch(themeModeProvider);
    final themeController = ref.read(themeModeProvider.notifier);
    final notifPrefs = ref.watch(notificationPreferencesProvider);
    final notifController = ref.read(notificationPreferencesProvider.notifier);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final isPrivate = ref.watch(privacyProvider);
    final privacyController = ref.read(privacyProvider.notifier);

    final currency = ref.watch(currencyProvider);
    final locale = ref.watch(localeProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.settingsTitle),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          StaggeredItem(
            index: 0,
            child: _SectionHeader(l10n.settingsPrivacySection),
          ),
          StaggeredItem(
            index: 1,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: SwitchListTile(
                  value: isPrivate,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      isPrivate
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                      color: scheme.primary,
                      size: 20,
                    ),
                  ),
                  title: Text(l10n.settingsPrivacyMode,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l10n.settingsPrivacyModeDesc),
                  onChanged: (_) => privacyController.toggle(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          StaggeredItem(
            index: 2,
            child: _SectionHeader(l10n.settingsAppearanceSection),
          ),
          StaggeredItem(
            index: 3,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: RadioGroup<ThemeMode>(
                  groupValue: mode,
                  onChanged: (m) {
                    if (m != null) themeController.setMode(m);
                  },
                  child: Column(
                    children: [
                      _ThemeTile(
                          mode: ThemeMode.system,
                          label: l10n.settingsThemeSystem),
                      const Divider(height: 1),
                      _ThemeTile(
                          mode: ThemeMode.light, label: l10n.settingsThemeLight),
                      const Divider(height: 1),
                      _ThemeTile(
                          mode: ThemeMode.dark, label: l10n.settingsThemeDark),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          StaggeredItem(
            index: 4,
            child: _SectionHeader(l10n.settingsNotificationsSection),
          ),
          StaggeredItem(
            index: 5,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                  children: [
                    SwitchListTile(
                      value: notifPrefs.enabled,
                      title: Text(l10n.settingsNotifEnable,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settingsNotifEnableDesc),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      onChanged: (value) async {
                        final ok = await notifController.setMasterEnabled(value);
                        if (!ok && context.mounted) {
                          showErrorSnackBar(
                              context, l10n.settingsNotifPermissionDenied);
                        }
                      },
                    ),
                    if (notifPrefs.enabled) ...[
                      const Divider(height: 1),
                      ListTile(
                        title: Text(l10n.settingsBillsTime,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(l10n.settingsBillsTimeDesc),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: scheme.primary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            notifPrefs.reminderTime.format(context),
                            style: TextStyle(
                              color: scheme.primary,
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                        ),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: notifPrefs.reminderTime,
                          );
                          if (picked != null) {
                            await notifController.setReminderTime(picked);
                          }
                        },
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.settingsAdvanceLabel,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [0, 1, 2, 3, 5].map((days) {
                                final isSelected =
                                    notifPrefs.daysInAdvance == days;
                                final label = days == 0
                                    ? l10n.settingsAdvanceSameDay
                                    : l10n.settingsAdvanceDaysBefore(days);
                                return ChoiceChip(
                                  label: Text(label),
                                  selected: isSelected,
                                  onSelected: (selected) {
                                    if (selected) {
                                      notifController.setDaysInAdvance(days);
                                    }
                                  },
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: notifPrefs.dailySummaryEnabled,
                        title: Text(l10n.settingsDailyReminder,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(l10n.settingsDailyReminderDesc),
                        onChanged: (val) {
                          notifController.setDailySummary(enabled: val);
                        },
                      ),
                      if (notifPrefs.dailySummaryEnabled)
                        ListTile(
                          title: Text(l10n.settingsDailyReminderTime,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: scheme.tertiary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              notifPrefs.dailySummaryTime.format(context),
                              style: TextStyle(
                                color: scheme.tertiary,
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          onTap: () async {
                            final picked = await showTimePicker(
                              context: context,
                              initialTime: notifPrefs.dailySummaryTime,
                            );
                            if (picked != null) {
                              await notifController.setDailySummary(
                                  time: picked);
                            }
                          },
                        ),
                      const Divider(height: 1),
                      SwitchListTile(
                        value: notifPrefs.budgetAlertsEnabled,
                        title: Text(l10n.settingsBudgetAlert,
                            style: const TextStyle(fontWeight: FontWeight.w600)),
                        subtitle: Text(l10n.settingsBudgetAlertDesc),
                        onChanged: (val) {
                          unawaited(notifController.setBudgetAlerts(val));
                        },
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: AnimatedPressCard(
                          onTap: () async {
                            await NotificationService.instance
                                .showTestNotification(l10n);
                            if (context.mounted) {
                              showSuccessSnackBar(
                                  context, l10n.settingsTestNotifSent);
                            }
                          },
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: scheme.primaryContainer,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.notifications_active_rounded,
                                    color: scheme.onPrimaryContainer, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.settingsTestNotif,
                                  style: TextStyle(
                                    color: scheme.onPrimaryContainer,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          StaggeredItem(
            index: 6,
            child: _SectionHeader(l10n.settingsCurrencySection),
          ),
          StaggeredItem(
            index: 7,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.attach_money_rounded,
                        color: scheme.primary, size: 20),
                  ),
                  title: Text(l10n.settingsCurrencyDisplay,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l10n.settingsCurrencyDisplayDesc),
                  trailing: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: DropdownButton<String>(
                      value: currency.code,
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(12),
                      isExpanded: true,
                      selectedItemBuilder: (context) => [
                        for (final c in AppCurrency.all)
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(_currencyLabel(l10n, c),
                                overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      items: [
                        for (final c in AppCurrency.all)
                          DropdownMenuItem(
                            value: c.code,
                            child: Text(_currencyLabel(l10n, c)),
                          ),
                      ],
                      onChanged: (code) {
                        if (code != null) {
                          unawaited(ref
                              .read(currencyProvider.notifier)
                              .setCurrency(AppCurrency.fromCode(code)));
                        }
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          StaggeredItem(
            index: 8,
            child: _SectionHeader(l10n.settingsLanguageSection),
          ),
          StaggeredItem(
            index: 9,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18)),
                  leading: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(Icons.translate_rounded,
                        color: scheme.primary, size: 20),
                  ),
                  title: Text(l10n.settingsLanguageDisplay,
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text(l10n.settingsLanguageDesc),
                  trailing: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 160),
                    child: DropdownButton<String>(
                      value: locale?.languageCode ?? 'system',
                      underline: const SizedBox.shrink(),
                      borderRadius: BorderRadius.circular(12),
                      isExpanded: true,
                      // Keep the collapsed value from forcing the tile wider than
                      // the longest menu item (e.g. es "Predeterminado del
                      // sistema"): show it right-aligned and ellipsized.
                      selectedItemBuilder: (context) => [
                        l10n.settingsLanguageSystem,
                        'Português',
                        'English',
                        'Español',
                      ]
                          .map((label) => Align(
                                alignment: Alignment.centerRight,
                                child: Text(label,
                                    overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      items: [
                        DropdownMenuItem(
                            value: 'system',
                            child: Text(l10n.settingsLanguageSystem)),
                        const DropdownMenuItem(
                            value: 'pt', child: Text('Português')),
                        const DropdownMenuItem(
                            value: 'en', child: Text('English')),
                        const DropdownMenuItem(
                            value: 'es', child: Text('Español')),
                      ],
                      onChanged: (code) {
                        final loc = (code == null || code == 'system')
                            ? null
                            : Locale(code);
                        unawaited(
                            ref.read(localeProvider.notifier).setLocale(loc));
                      },
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          StaggeredItem(
            index: 10,
            child: _SectionHeader(l10n.settingsHelpSection),
          ),
          StaggeredItem(
            index: 11,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                  children: [
                    ListTile(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.help_outline_rounded,
                            color: scheme.primary, size: 20),
                      ),
                      title: Text(l10n.helpTitle,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.helpSubtitle),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                            builder: (_) => const HelpScreen()),
                      ),
                    ),
                    const Divider(height: 1, indent: 16, endIndent: 16),
                    ListTile(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.school_outlined,
                            color: scheme.primary, size: 20),
                      ),
                      title: Text(l10n.settingsReplayTutorial,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settingsReplayTutorialDesc),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        // Return to the shell, then re-arm the tour —
                        // MainShell's listener starts the showcase.
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                        ref.read(tutorialSeenProvider.notifier).reset();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          StaggeredItem(
            index: 12,
            child: _SectionHeader(l10n.settingsAccountSection),
          ),
          StaggeredItem(
            index: 13,
            child: AnimatedPressCard(
              borderRadius: BorderRadius.circular(18),
              child: Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18)),
                child: Column(
                  children: [
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.lock_outline_rounded,
                            color: scheme.primary, size: 20),
                      ),
                      title: Text(l10n.settingsChangePassword,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(l10n.settingsChangePasswordDesc),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () =>
                          showUpdatePasswordSheet(context, dismissible: true),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: scheme.error.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.delete_forever_rounded,
                            color: scheme.error, size: 20),
                      ),
                      title: Text(l10n.settingsDeleteAccount,
                          style: TextStyle(
                              fontWeight: FontWeight.w700, color: scheme.error)),
                      subtitle: Text(l10n.settingsDeleteAccountDesc),
                      onTap: () => _confirmDeleteAccount(context, ref),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Two-step destructive confirmation, then permanently deletes the account via
/// [AuthRepository.deleteAccount]. On success the auth-state change makes the
/// router redirect back to login.
Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
  final scheme = Theme.of(context).colorScheme;
  final l10n = AppLocalizations.of(context);

  final step1 = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
      title: Text(l10n.deleteAccountTitle),
      content: Text(l10n.deleteAccountWarning),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonCancel),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.commonContinue),
        ),
      ],
    ),
  );
  if (step1 != true || !context.mounted) return;

  final step2 = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.deleteAccountConfirmTitle),
      content: Text(l10n.deleteAccountConfirmBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx, false),
          child: Text(l10n.commonBack),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.deleteAccountFinal),
        ),
      ],
    ),
  );
  if (step2 != true || !context.mounted) return;

  // Blocking spinner while the RPC runs.
  unawaited(showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const Center(child: CircularProgressIndicator()),
  ));

  try {
    await ref.read(authRepositoryProvider).deleteAccount();
    // Success: the router redirects to login. Close the spinner if still up.
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  } catch (e) {
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop(); // dismiss spinner
      showErrorSnackBar(context, localizeError(context, e));
    }
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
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
