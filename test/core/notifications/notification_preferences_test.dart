// Flutter imports:
import 'package:flutter/material.dart' show TimeOfDay;

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/notifications/notification_preferences.dart';

void main() {
  group('NotificationPreferences', () {
    test('defaults são conservadores (tudo desligado)', () {
      const p = NotificationPreferences();
      expect(p.enabled, isFalse);
      expect(p.dailySummaryEnabled, isFalse);
      expect(p.budgetAlertsEnabled, isFalse);
      expect(p.reminderHour, 9);
      expect(p.dailySummaryHour, 20);
    });

    test('toMap/fromMap faz round-trip sem perder campos', () {
      const original = NotificationPreferences(
        enabled: true,
        reminderHour: 7,
        reminderMinute: 30,
        daysInAdvance: 2,
        dailySummaryEnabled: true,
        dailySummaryHour: 21,
        dailySummaryMinute: 15,
        budgetAlertsEnabled: true,
      );

      final restored = NotificationPreferences.fromMap(original.toMap());

      expect(restored.enabled, original.enabled);
      expect(restored.reminderHour, original.reminderHour);
      expect(restored.reminderMinute, original.reminderMinute);
      expect(restored.daysInAdvance, original.daysInAdvance);
      expect(restored.dailySummaryEnabled, original.dailySummaryEnabled);
      expect(restored.dailySummaryHour, original.dailySummaryHour);
      expect(restored.dailySummaryMinute, original.dailySummaryMinute);
      expect(restored.budgetAlertsEnabled, original.budgetAlertsEnabled);
    });

    test('fromMap tolera mapa vazio caindo nos defaults', () {
      final p = NotificationPreferences.fromMap(<String, dynamic>{});
      expect(p.enabled, isFalse);
      expect(p.reminderHour, 9);
      expect(p.dailySummaryMinute, 0);
    });

    test('getters de horário refletem hora/minuto', () {
      const p = NotificationPreferences(
        reminderHour: 8,
        reminderMinute: 45,
        dailySummaryHour: 22,
        dailySummaryMinute: 5,
      );
      expect(p.reminderTime, const TimeOfDay(hour: 8, minute: 45));
      expect(p.dailySummaryTime, const TimeOfDay(hour: 22, minute: 5));
    });

    test('copyWith altera só o campo informado', () {
      const p = NotificationPreferences(enabled: false, reminderHour: 9);
      final updated = p.copyWith(enabled: true);
      expect(updated.enabled, isTrue);
      expect(updated.reminderHour, 9); // preservado
    });
  });
}
