// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/notifications/notification_preferences.dart';

void main() {
  group('NotificationPreferences', () {
    test('toMap/fromMap roundtrip preserves budgetAlertsEnabled', () {
      const prefs = NotificationPreferences(
        enabled: true,
        daysInAdvance: 2,
        dailySummaryEnabled: true,
        budgetAlertsEnabled: true,
      );
      final restored = NotificationPreferences.fromMap(prefs.toMap());
      expect(restored.enabled, isTrue);
      expect(restored.daysInAdvance, 2);
      expect(restored.dailySummaryEnabled, isTrue);
      expect(restored.budgetAlertsEnabled, isTrue);
    });

    test('copyWith updates only budgetAlertsEnabled', () {
      const prefs = NotificationPreferences(enabled: true);
      final next = prefs.copyWith(budgetAlertsEnabled: true);
      expect(next.budgetAlertsEnabled, isTrue);
      expect(next.enabled, isTrue);
    });

    test('budgetAlertsEnabled defaults to false', () {
      expect(const NotificationPreferences().budgetAlertsEnabled, isFalse);
      expect(
          NotificationPreferences.fromMap(const {}).budgetAlertsEnabled, isFalse);
    });
  });
}
