// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/app/locale_provider.dart';
import 'package:saldocerto/core/notifications/notification_preferences.dart';
import 'package:saldocerto/core/notifications/notification_service.dart';
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/l10n/l10n_resolver.dart';

/// Manages full notification preferences (master switch, reminder time, days in advance, daily summary).
final notificationPreferencesProvider = NotifierProvider<NotificationPreferencesController, NotificationPreferences>(
  NotificationPreferencesController.new,
);

class NotificationPreferencesController extends Notifier<NotificationPreferences> {
  // Base names; the real SharedPreferences keys are scoped to the signed-in
  // account so one account's notification schedule never bleeds to another on a
  // shared device — see CLAUDE.md § "Account isolation".
  static const _keyEnabled = 'notifications_enabled';
  static const _keyHour = 'notif_remind_hour';
  static const _keyMinute = 'notif_remind_minute';
  static const _keyDaysAdvance = 'notif_days_advance';
  static const _keyDailyEnabled = 'notif_daily_enabled';
  static const _keyDailyHour = 'notif_daily_hour';
  static const _keyDailyMinute = 'notif_daily_minute';
  static const _keyBudgetAlerts = 'notif_budget_alerts';
  static const _keyCardReminders = 'notif_card_reminders';
  static const _keyWeeklyEnabled = 'notif_weekly_enabled';
  static const _keyWeeklyHour = 'notif_weekly_hour';
  static const _keyWeeklyMinute = 'notif_weekly_minute';

  /// The signed-in account id the current keys are scoped to (null = signed out).
  String? _uid;

  @override
  NotificationPreferences build() {
    // Re-key (and reload) on account change so settings reset to the new
    // account's own choices instead of inheriting the previous one's.
    _uid = ref.watch(authUserIdProvider);
    if (_uid == null) return const NotificationPreferences();
    _load();
    return const NotificationPreferences();
  }

  Future<void> _load() async {
    final uid = _uid;
    if (uid == null) return;
    final prefs = await SharedPreferences.getInstance();
    // Ignore a late load that resolved after the account changed.
    if (_uid != uid) return;
    String k(String base) => userScopedKey(base, uid)!;
    final loaded = NotificationPreferences(
      enabled: prefs.getBool(k(_keyEnabled)) ?? false,
      reminderHour: prefs.getInt(k(_keyHour)) ?? 9,
      reminderMinute: prefs.getInt(k(_keyMinute)) ?? 0,
      daysInAdvance: prefs.getInt(k(_keyDaysAdvance)) ?? 0,
      dailySummaryEnabled: prefs.getBool(k(_keyDailyEnabled)) ?? false,
      dailySummaryHour: prefs.getInt(k(_keyDailyHour)) ?? 20,
      dailySummaryMinute: prefs.getInt(k(_keyDailyMinute)) ?? 0,
      budgetAlertsEnabled: prefs.getBool(k(_keyBudgetAlerts)) ?? false,
      cardInvoiceRemindersEnabled: prefs.getBool(k(_keyCardReminders)) ?? false,
      weeklyReviewEnabled: prefs.getBool(k(_keyWeeklyEnabled)) ?? false,
      weeklyReviewHour: prefs.getInt(k(_keyWeeklyHour)) ?? 20,
      weeklyReviewMinute: prefs.getInt(k(_keyWeeklyMinute)) ?? 0,
    );
    if (loaded != state) {
      state = loaded;
      if (loaded.enabled) {
        await _reschedule();
      }
    }
  }

  Future<void> _save(NotificationPreferences prefs) async {
    final uid = _uid;
    if (uid == null) return; // signed out: nothing to persist
    state = prefs;
    final sp = await SharedPreferences.getInstance();
    String k(String base) => userScopedKey(base, uid)!;
    await sp.setBool(k(_keyEnabled), prefs.enabled);
    await sp.setInt(k(_keyHour), prefs.reminderHour);
    await sp.setInt(k(_keyMinute), prefs.reminderMinute);
    await sp.setInt(k(_keyDaysAdvance), prefs.daysInAdvance);
    await sp.setBool(k(_keyDailyEnabled), prefs.dailySummaryEnabled);
    await sp.setInt(k(_keyDailyHour), prefs.dailySummaryHour);
    await sp.setInt(k(_keyDailyMinute), prefs.dailySummaryMinute);
    await sp.setBool(k(_keyBudgetAlerts), prefs.budgetAlertsEnabled);
    await sp.setBool(k(_keyCardReminders), prefs.cardInvoiceRemindersEnabled);
    await sp.setBool(k(_keyWeeklyEnabled), prefs.weeklyReviewEnabled);
    await sp.setInt(k(_keyWeeklyHour), prefs.weeklyReviewHour);
    await sp.setInt(k(_keyWeeklyMinute), prefs.weeklyReviewMinute);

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
    await _save(state.copyWith(reminderHour: time.hour, reminderMinute: time.minute));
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
    await _save(
      next.copyWith(
        dailySummaryEnabled: enabled ?? state.dailySummaryEnabled,
        dailySummaryHour: time?.hour ?? state.dailySummaryHour,
        dailySummaryMinute: time?.minute ?? state.dailySummaryMinute,
      ),
    );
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

  /// Toggles reminders before each credit card's invoice closes and is due.
  Future<void> setCardInvoiceReminders(bool enabled) async {
    var next = state;
    if (enabled && !state.enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return;
      next = next.copyWith(enabled: true);
    }
    await _save(next.copyWith(cardInvoiceRemindersEnabled: enabled));
  }

  /// Toggles or updates the Sunday-evening weekly recap.
  Future<void> setWeeklyReview({bool? enabled, TimeOfDay? time}) async {
    var next = state;
    if (enabled != null && enabled && !state.enabled) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return;
      next = next.copyWith(enabled: true);
    }
    await _save(
      next.copyWith(
        weeklyReviewEnabled: enabled ?? state.weeklyReviewEnabled,
        weeklyReviewHour: time?.hour ?? state.weeklyReviewHour,
        weeklyReviewMinute: time?.minute ?? state.weeklyReviewMinute,
      ),
    );
  }

  /// Re-schedules all reminders if notifications are enabled.
  Future<void> rescheduleIfEnabled() async {
    if (state.enabled) {
      await _reschedule();
    }
  }

  Future<void> _reschedule() async {
    final bills = ref.read(recurringControllerProvider).asData?.value ?? [];
    final cards = (ref.read(accountsControllerProvider).asData?.value ?? [])
        .where((a) => a.isCard && a.closingDay != null && a.dueDay != null)
        .toList();
    await NotificationService.instance.scheduleAll(
      l10n: resolveL10n(ref.read(localeProvider)),
      bills: bills,
      cards: cards,
      prefs: state,
    );
  }
}
