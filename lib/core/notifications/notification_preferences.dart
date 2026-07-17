// Flutter imports:
import 'package:flutter/material.dart';

/// Immutable configuration for user notification preferences.
class NotificationPreferences {
  const NotificationPreferences({
    this.enabled = false,
    this.reminderHour = 9,
    this.reminderMinute = 0,
    this.daysInAdvance = 0,
    this.dailySummaryEnabled = false,
    this.dailySummaryHour = 20,
    this.dailySummaryMinute = 0,
    this.budgetAlertsEnabled = false,
    this.cardInvoiceRemindersEnabled = false,
    this.weeklyReviewEnabled = false,
    this.weeklyReviewHour = 20,
    this.weeklyReviewMinute = 0,
  });

  final bool enabled;
  final int reminderHour;
  final int reminderMinute;
  final int daysInAdvance;
  final bool dailySummaryEnabled;
  final int dailySummaryHour;
  final int dailySummaryMinute;

  /// Fire an immediate alert when a category's spending passes its limit.
  final bool budgetAlertsEnabled;

  /// Remind before each credit card's invoice closes and falls due.
  final bool cardInvoiceRemindersEnabled;

  /// A Sunday-evening recap of the week — "what you held, what you blew".
  final bool weeklyReviewEnabled;
  final int weeklyReviewHour;
  final int weeklyReviewMinute;

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  TimeOfDay get dailySummaryTime =>
      TimeOfDay(hour: dailySummaryHour, minute: dailySummaryMinute);

  TimeOfDay get weeklyReviewTime =>
      TimeOfDay(hour: weeklyReviewHour, minute: weeklyReviewMinute);

  NotificationPreferences copyWith({
    bool? enabled,
    int? reminderHour,
    int? reminderMinute,
    int? daysInAdvance,
    bool? dailySummaryEnabled,
    int? dailySummaryHour,
    int? dailySummaryMinute,
    bool? budgetAlertsEnabled,
    bool? cardInvoiceRemindersEnabled,
    bool? weeklyReviewEnabled,
    int? weeklyReviewHour,
    int? weeklyReviewMinute,
  }) {
    return NotificationPreferences(
      enabled: enabled ?? this.enabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      daysInAdvance: daysInAdvance ?? this.daysInAdvance,
      dailySummaryEnabled: dailySummaryEnabled ?? this.dailySummaryEnabled,
      dailySummaryHour: dailySummaryHour ?? this.dailySummaryHour,
      dailySummaryMinute: dailySummaryMinute ?? this.dailySummaryMinute,
      budgetAlertsEnabled: budgetAlertsEnabled ?? this.budgetAlertsEnabled,
      cardInvoiceRemindersEnabled:
          cardInvoiceRemindersEnabled ?? this.cardInvoiceRemindersEnabled,
      weeklyReviewEnabled: weeklyReviewEnabled ?? this.weeklyReviewEnabled,
      weeklyReviewHour: weeklyReviewHour ?? this.weeklyReviewHour,
      weeklyReviewMinute: weeklyReviewMinute ?? this.weeklyReviewMinute,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'enabled': enabled,
      'reminderHour': reminderHour,
      'reminderMinute': reminderMinute,
      'daysInAdvance': daysInAdvance,
      'dailySummaryEnabled': dailySummaryEnabled,
      'dailySummaryHour': dailySummaryHour,
      'dailySummaryMinute': dailySummaryMinute,
      'budgetAlertsEnabled': budgetAlertsEnabled,
      'cardInvoiceRemindersEnabled': cardInvoiceRemindersEnabled,
      'weeklyReviewEnabled': weeklyReviewEnabled,
      'weeklyReviewHour': weeklyReviewHour,
      'weeklyReviewMinute': weeklyReviewMinute,
    };
  }

  factory NotificationPreferences.fromMap(Map<String, dynamic> map) {
    return NotificationPreferences(
      enabled: (map['enabled'] as bool?) ?? false,
      reminderHour: (map['reminderHour'] as int?) ?? 9,
      reminderMinute: (map['reminderMinute'] as int?) ?? 0,
      daysInAdvance: (map['daysInAdvance'] as int?) ?? 0,
      dailySummaryEnabled: (map['dailySummaryEnabled'] as bool?) ?? false,
      dailySummaryHour: (map['dailySummaryHour'] as int?) ?? 20,
      dailySummaryMinute: (map['dailySummaryMinute'] as int?) ?? 0,
      budgetAlertsEnabled: (map['budgetAlertsEnabled'] as bool?) ?? false,
      cardInvoiceRemindersEnabled:
          (map['cardInvoiceRemindersEnabled'] as bool?) ?? false,
      weeklyReviewEnabled: (map['weeklyReviewEnabled'] as bool?) ?? false,
      weeklyReviewHour: (map['weeklyReviewHour'] as int?) ?? 20,
      weeklyReviewMinute: (map['weeklyReviewMinute'] as int?) ?? 0,
    );
  }
}
