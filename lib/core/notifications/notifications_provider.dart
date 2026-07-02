// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../../app/locale_provider.dart';
import '../../features/recurring/presentation/recurring_controller.dart';
import '../../l10n/l10n_resolver.dart';
import 'notification_preferences.dart';
import 'notification_service.dart';

/// Legacy proxy provider for backward compatibility.
final notificationsEnabledProvider = Provider<bool>((ref) {
  return ref.watch(notificationPreferencesProvider).enabled;
});

/// Manages full notification preferences (master switch, reminder time, days in advance, daily summary).
final notificationPreferencesProvider =
    NotifierProvider<NotificationPreferencesController, NotificationPreferences>(
        NotificationPreferencesController.new);

class NotificationPreferencesController
    extends Notifier<NotificationPreferences> {
  static const _keyEnabled = 'notifications_enabled';
  static const _keyHour = 'notif_remind_hour';
  static const _keyMinute = 'notif_remind_minute';
  static const _keyDaysAdvance = 'notif_days_advance';
  static const _keyDailyEnabled = 'notif_daily_enabled';
  static const _keyDailyHour = 'notif_daily_hour';
  static const _keyDailyMinute = 'notif_daily_minute';
  static const _keyBudgetAlerts = 'notif_budget_alerts';

  @override
  NotificationPreferences build() {
    _load();
    return const NotificationPreferences();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final loaded = NotificationPreferences(
      enabled: prefs.getBool(_keyEnabled) ?? false,
      reminderHour: prefs.getInt(_keyHour) ?? 9,
      reminderMinute: prefs.getInt(_keyMinute) ?? 0,
      daysInAdvance: prefs.getInt(_keyDaysAdvance) ?? 0,
      dailySummaryEnabled: prefs.getBool(_keyDailyEnabled) ?? false,
      dailySummaryHour: prefs.getInt(_keyDailyHour) ?? 20,
      dailySummaryMinute: prefs.getInt(_keyDailyMinute) ?? 0,
      budgetAlertsEnabled: prefs.getBool(_keyBudgetAlerts) ?? false,
    );
    if (loaded != state) {
      state = loaded;
      if (loaded.enabled) {
        await _reschedule();
      }
    }
  }

  Future<void> _save(NotificationPreferences prefs) async {
    state = prefs;
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_keyEnabled, prefs.enabled);
    await sp.setInt(_keyHour, prefs.reminderHour);
    await sp.setInt(_keyMinute, prefs.reminderMinute);
    await sp.setInt(_keyDaysAdvance, prefs.daysInAdvance);
    await sp.setBool(_keyDailyEnabled, prefs.dailySummaryEnabled);
    await sp.setInt(_keyDailyHour, prefs.dailySummaryHour);
    await sp.setInt(_keyDailyMinute, prefs.dailySummaryMinute);
    await sp.setBool(_keyBudgetAlerts, prefs.budgetAlertsEnabled);

    if (prefs.enabled) {
      await _reschedule();
    } else {
      await NotificationService.instance.cancelAll();
    }
  }

  /// Turns reminders on (asks OS permission) or off.
  Future<bool> setMasterEnabled(bool value) async {
    if (value) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return false;
    }
    await _save(state.copyWith(enabled: value));
    return true;
  }

  /// Updates the custom reminder time for recurring bills.
  Future<void> setReminderTime(TimeOfDay time) async {
    await _save(state.copyWith(
      reminderHour: time.hour,
      reminderMinute: time.minute,
    ));
  }

  /// Updates how many days in advance recurring bills are alerted.
  Future<void> setDaysInAdvance(int days) async {
    await _save(state.copyWith(daysInAdvance: days));
  }

  /// Toggles or updates the daily habit reminder.
  Future<void> setDailySummary({bool? enabled, TimeOfDay? time}) async {
    var next = state;
    if (enabled != null && enabled && !state.enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return;
      next = next.copyWith(enabled: true);
    }
    await _save(next.copyWith(
      dailySummaryEnabled: enabled ?? state.dailySummaryEnabled,
      dailySummaryHour: time?.hour ?? state.dailySummaryHour,
      dailySummaryMinute: time?.minute ?? state.dailySummaryMinute,
    ));
  }

  /// Toggles immediate alerts when a category passes its budget limit.
  Future<void> setBudgetAlerts(bool enabled) async {
    var next = state;
    if (enabled && !state.enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return;
      next = next.copyWith(enabled: true);
    }
    await _save(next.copyWith(budgetAlertsEnabled: enabled));
  }

  /// Re-schedules all reminders if notifications are enabled.
  Future<void> rescheduleIfEnabled() async {
    if (state.enabled) {
      await _reschedule();
    }
  }

  Future<void> _reschedule() async {
    final bills = ref.read(recurringControllerProvider).asData?.value ?? [];
    await NotificationService.instance.scheduleAll(
      l10n: resolveL10n(ref.read(localeProvider)),
      bills: bills,
      prefs: state,
    );
  }
}
