// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/notifications/notification_service.dart';
import '../../../core/notifications/notifications_provider.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../l10n/app_localizations.dart';
import 'settings_widgets.dart';

/// Notifications sub-page: master switch, bill reminders, daily summary and
/// budget alerts, plus a test-notification action.
class NotificationSettingsScreen extends ConsumerWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final notifPrefs = ref.watch(notificationPreferencesProvider);
    final notifController = ref.read(notificationPreferencesProvider.notifier);

    return SettingsSubScreen(
      title: l10n.settingsNotificationsSection,
      children: [
        SettingsGroupCard(
          children: [
            SettingsSwitchRow(
              value: notifPrefs.enabled,
              title: l10n.settingsNotifEnable,
              subtitle: l10n.settingsNotifEnableDesc,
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
                trailing: _TimeChip(
                  label: notifPrefs.reminderTime.format(context),
                  color: scheme.primary,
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
                        final isSelected = notifPrefs.daysInAdvance == days;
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
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: _TimeChip(
                    label: notifPrefs.dailySummaryTime.format(context),
                    color: scheme.tertiary,
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: notifPrefs.dailySummaryTime,
                    );
                    if (picked != null) {
                      await notifController.setDailySummary(time: picked);
                    }
                  },
                ),
              const Divider(height: 1),
              SwitchListTile(
                value: notifPrefs.weeklyReviewEnabled,
                title: Text(l10n.settingsWeeklyReview,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(l10n.settingsWeeklyReviewDesc),
                onChanged: (val) {
                  unawaited(notifController.setWeeklyReview(enabled: val));
                },
              ),
              if (notifPrefs.weeklyReviewEnabled)
                ListTile(
                  title: Text(l10n.settingsWeeklyReviewTime,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  trailing: _TimeChip(
                    label: notifPrefs.weeklyReviewTime.format(context),
                    color: scheme.tertiary,
                  ),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: notifPrefs.weeklyReviewTime,
                    );
                    if (picked != null) {
                      await notifController.setWeeklyReview(time: picked);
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
              SwitchListTile(
                value: notifPrefs.cardInvoiceRemindersEnabled,
                title: Text(l10n.settingsCardReminder,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(l10n.settingsCardReminderDesc),
                onChanged: (val) {
                  unawaited(notifController.setCardInvoiceReminders(val));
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
                      showSuccessSnackBar(context, l10n.settingsTestNotifSent);
                    }
                  },
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      color: scheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadii.md),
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
      ],
    );
  }
}

/// Rounded, tinted pill showing a formatted time value.
class _TimeChip extends StatelessWidget {
  const _TimeChip({required this.label, required this.color});
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(AppRadii.sm),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w800,
          fontSize: 15,
        ),
      ),
    );
  }
}
