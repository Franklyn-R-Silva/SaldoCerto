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

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  TimeOfDay get dailySummaryTime =>
      TimeOfDay(hour: dailySummaryHour, minute: dailySummaryMinute);

  NotificationPreferences copyWith({
    bool? enabled,
    int? reminderHour,
    int? reminderMinute,
    int? daysInAdvance,
    bool? dailySummaryEnabled,
    int? dailySummaryHour,
    int? dailySummaryMinute,
    bool? budgetAlertsEnabled,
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
    );
  }
}
