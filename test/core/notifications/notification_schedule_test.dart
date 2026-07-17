// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// Project imports:
import 'package:saldocerto/core/notifications/notification_service.dart';

void main() {
  setUpAll(() {
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
  });

  tz.TZDateTime at(int y, int m, int d, [int h = 0, int min = 0]) =>
      tz.TZDateTime(tz.local, y, m, d, h, min);

  group('NotificationService.nextBillDue', () {
    test('clamps the due day to the last day of a short month', () {
      final when = NotificationService.nextBillDue(
        dueDay: 31,
        hour: 9,
        minute: 0,
        daysInAdvance: 0,
        now: at(2026, 2, 1),
      );
      expect(when.month, 2);
      expect(when.day, 28); // 2026 is not a leap year
      expect(when.hour, 9);
    });

    test('clamps day 31 to 30 in a 30-day month (April)', () {
      final when = NotificationService.nextBillDue(
        dueDay: 31,
        hour: 9,
        minute: 0,
        daysInAdvance: 0,
        now: at(2026, 4, 1),
      );
      expect(when.month, 4);
      expect(when.day, 30);
    });

    test('keeps day 31 in a 31-day month', () {
      final when = NotificationService.nextBillDue(
        dueDay: 31,
        hour: 9,
        minute: 0,
        daysInAdvance: 0,
        now: at(2026, 1, 1),
      );
      expect(when.month, 1);
      expect(when.day, 31);
    });

    test('subtracts the advance days', () {
      final when = NotificationService.nextBillDue(
        dueDay: 10,
        hour: 9,
        minute: 0,
        daysInAdvance: 3,
        now: at(2026, 2, 1),
      );
      expect(when.month, 2);
      expect(when.day, 7);
    });

    test('rolls to next month when this month already passed', () {
      final when = NotificationService.nextBillDue(
        dueDay: 10,
        hour: 9,
        minute: 0,
        daysInAdvance: 0,
        now: at(2026, 2, 20),
      );
      expect(when.month, 3);
      expect(when.day, 10);
    });

    test('rolls the year across December', () {
      final when = NotificationService.nextBillDue(
        dueDay: 10,
        hour: 9,
        minute: 0,
        daysInAdvance: 0,
        now: at(2026, 12, 20),
      );
      expect(when.year, 2027);
      expect(when.month, 1);
      expect(when.day, 10);
    });
  });

  group('NotificationService.nextTimeOfDay', () {
    test('schedules today when the time is still ahead', () {
      final when = NotificationService.nextTimeOfDay(
        hour: 9,
        minute: 0,
        now: at(2026, 7, 2, 8, 0),
      );
      expect(when.day, 2);
      expect(when.hour, 9);
    });

    test('schedules tomorrow when the time already passed', () {
      final when = NotificationService.nextTimeOfDay(
        hour: 9,
        minute: 0,
        now: at(2026, 7, 2, 9, 30),
      );
      expect(when.day, 3);
      expect(when.hour, 9);
    });
  });

  group('NotificationService.nextWeekday (weekly review)', () {
    // In July 2026 the Sundays are the 5th, 12th, 19th and 26th.
    test('from a weekday, jumps to the coming Sunday at the set time', () {
      final when = NotificationService.nextWeekday(
        weekday: DateTime.sunday,
        hour: 20,
        minute: 0,
        now: at(2026, 7, 17, 12, 0), // a Friday
      );
      expect(when.weekday, DateTime.sunday);
      expect(when.day, 19);
      expect(when.hour, 20);
    });

    test('on Sunday before the time, schedules the same day', () {
      final when = NotificationService.nextWeekday(
        weekday: DateTime.sunday,
        hour: 20,
        minute: 0,
        now: at(2026, 7, 19, 8, 0),
      );
      expect(when.weekday, DateTime.sunday);
      expect(when.day, 19);
    });

    test('on Sunday after the time, jumps a full week', () {
      final when = NotificationService.nextWeekday(
        weekday: DateTime.sunday,
        hour: 20,
        minute: 0,
        now: at(2026, 7, 19, 21, 0),
      );
      expect(when.weekday, DateTime.sunday);
      expect(when.day, 26);
    });
  });
}
