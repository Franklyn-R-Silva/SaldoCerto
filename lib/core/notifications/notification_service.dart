// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// Project imports:
import '../../features/accounts/domain/account.dart';
import '../../features/recurring/domain/recurring_bill.dart';
import '../../l10n/app_localizations.dart';
import '../formatting/formatters.dart';
import '../logging/app_logger.dart';
import 'notification_preferences.dart';

/// Local notification scheduling service with custom time and advance alert support.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> init() async {
    if (kIsWeb) return;
    try {
      tzdata.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('America/Sao_Paulo'));
      const android = AndroidInitializationSettings('@mipmap/ic_launcher');
      const settings = InitializationSettings(
        android: android,
        iOS: DarwinInitializationSettings(),
      );
      await _plugin.initialize(settings: settings);
      _ready = true;
    } catch (e) {
      log.w('Notificações indisponíveis: $e');
    }
  }

  /// Asks for the OS notification permission (Android 13+ / iOS).
  Future<bool> requestPermission() async {
    if (kIsWeb || !_ready) return false;
    final android = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    final iOS = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    final a = await android?.requestNotificationsPermission();
    final i = await iOS?.requestPermissions(
        alert: true, badge: true, sound: true);
    return a ?? i ?? false;
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_ready) return;
    await _plugin.cancelAll();
  }

  /// Dispatches an immediate test notification to verify OS settings.
  Future<void> showTestNotification(AppLocalizations l10n) async {
    if (kIsWeb || !_ready) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'test_channel',
        l10n.notifTestChannelName,
        channelDescription: l10n.notifTestChannelDesc,
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.show(
      id: 999999,
      title: l10n.notifTestTitle,
      body: l10n.notifTestBody,
      notificationDetails: details,
    );
  }

  /// Immediate alert fired when a category's spending passes its budget limit.
  Future<void> showBudgetAlert({
    required AppLocalizations l10n,
    required String categoryName,
    required double spent,
    required double limit,
  }) async {
    if (kIsWeb || !_ready) return;
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        'budget_alerts',
        l10n.notifBudgetChannelName,
        channelDescription: l10n.notifBudgetChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _plugin.show(
      // Stable per-category id so re-alerts replace the previous one.
      id: 700000 + (categoryName.hashCode & 0xffff),
      title: l10n.notifBudgetTitle(categoryName),
      body: l10n.notifBudgetBody(
        Formatters.money(spent),
        Formatters.money(limit),
        categoryName,
      ),
      notificationDetails: details,
    );
  }

  /// Reschedules all alerts based on user preferences.
  Future<void> scheduleAll({
    required AppLocalizations l10n,
    required List<RecurringBill> bills,
    required NotificationPreferences prefs,
    List<Account> cards = const [],
  }) async {
    if (kIsWeb || !_ready) return;
    await _plugin.cancelAll();
    if (!prefs.enabled) return;

    final billsDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'bills',
        l10n.notifBillsChannelName,
        channelDescription: l10n.notifBillsChannelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: const DarwinNotificationDetails(),
    );

    // 1. Schedule bills reminders (expenses only — income is not a payable due).
    for (final b in bills.where((b) => b.active && b.isExpense)) {
      final when = nextBillDue(
        dueDay: b.dueDay,
        hour: prefs.reminderHour,
        minute: prefs.reminderMinute,
        daysInAdvance: prefs.daysInAdvance,
      );

      if (b.isPeriod) {
        final dueMonth = DateTime(when.year, when.month, 1);
        if (!b.isActiveInMonth(dueMonth)) continue;
      }

      final advanceText = prefs.daysInAdvance == 0
          ? l10n.notifBillDueToday(b.dueDay)
          : l10n.notifBillDueInDays(prefs.daysInAdvance, b.dueDay);

      // `dayOfMonthAndTime` repeats on the SAME day-of-month as the first
      // schedule, which is wrong for days 29–31 (they'd fire on the clamped day
      // every month). For those, schedule a one-shot at the correct clamped date
      // for the upcoming month; the app reschedules on open/changes, so the next
      // month's reminder lands on its own correct day. Days ≤ 28 keep the
      // reliable monthly repeat. Period bills are always one-shot.
      final repeatMonthly = !b.isPeriod && b.dueDay <= 28;

      await _plugin.zonedSchedule(
        id: b.id.hashCode & 0x7fffffff,
        title: l10n.notifBillReminderTitle(b.name),
        body: l10n.notifBillBody(
            b.name, advanceText, Formatters.money(b.amount)),
        scheduledDate: when,
        notificationDetails: billsDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents:
            repeatMonthly ? DateTimeComponents.dayOfMonthAndTime : null,
      );
    }

    // 1b. Credit-card invoice reminders — one before it closes, one before the
    // payment is due. The billing period is continuous, so the closing day and
    // due day are enough (same day-of-month logic as bills).
    if (prefs.cardInvoiceRemindersEnabled) {
      final cardDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'card_invoices',
          l10n.notifCardChannelName,
          channelDescription: l10n.notifCardChannelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(),
      );

      for (final c in cards) {
        final closingDay = c.closingDay;
        final dueDay = c.dueDay;
        if (closingDay == null || dueDay == null) continue;

        // Closing reminder.
        await _plugin.zonedSchedule(
          id: 500000 + (c.id.hashCode & 0xffff),
          title: l10n.notifCardClosingTitle(c.name),
          body: prefs.daysInAdvance == 0
              ? l10n.notifCardClosesToday(closingDay)
              : l10n.notifCardClosesInDays(prefs.daysInAdvance, closingDay),
          scheduledDate: nextBillDue(
            dueDay: closingDay,
            hour: prefs.reminderHour,
            minute: prefs.reminderMinute,
            daysInAdvance: prefs.daysInAdvance,
          ),
          notificationDetails: cardDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents:
              closingDay <= 28 ? DateTimeComponents.dayOfMonthAndTime : null,
        );

        // Due (payment) reminder.
        await _plugin.zonedSchedule(
          id: 560000 + (c.id.hashCode & 0xffff),
          title: l10n.notifCardDueTitle(c.name),
          body: prefs.daysInAdvance == 0
              ? l10n.notifCardDueToday(dueDay)
              : l10n.notifCardDueInDays(prefs.daysInAdvance, dueDay),
          scheduledDate: nextBillDue(
            dueDay: dueDay,
            hour: prefs.reminderHour,
            minute: prefs.reminderMinute,
            daysInAdvance: prefs.daysInAdvance,
          ),
          notificationDetails: cardDetails,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          matchDateTimeComponents:
              dueDay <= 28 ? DateTimeComponents.dayOfMonthAndTime : null,
        );
      }
    }

    // 2. Schedule daily financial summary if enabled
    if (prefs.dailySummaryEnabled) {
      final dailyWhen = nextTimeOfDay(
        hour: prefs.dailySummaryHour,
        minute: prefs.dailySummaryMinute,
      );

      final dailyDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_summary',
          l10n.notifDailyChannelName,
          channelDescription: l10n.notifDailyChannelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        id: 888888,
        title: l10n.notifDailyTitle,
        body: l10n.notifDailyBody,
        scheduledDate: dailyWhen,
        notificationDetails: dailyDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }

    // 3. Weekly Sunday-evening recap — the "how was your week?" habit nudge
    // (holds vs. blows). Repeats weekly on the same weekday/time.
    if (prefs.weeklyReviewEnabled) {
      final weeklyWhen = nextWeekday(
        weekday: DateTime.sunday,
        hour: prefs.weeklyReviewHour,
        minute: prefs.weeklyReviewMinute,
      );

      final weeklyDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'weekly_review',
          l10n.notifWeeklyChannelName,
          channelDescription: l10n.notifWeeklyChannelDesc,
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: const DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        id: 888889,
        title: l10n.notifWeeklyTitle,
        body: l10n.notifWeeklyBody,
        scheduledDate: weeklyWhen,
        notificationDetails: weeklyDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  /// Next occurrence of [weekday] (DateTime.monday..sunday) at [hour]:[minute]:
  /// today if that's the weekday and the time is still ahead of [now],
  /// otherwise the next matching weekday. [now] is injectable for tests.
  @visibleForTesting
  static tz.TZDateTime nextWeekday({
    required int weekday,
    required int hour,
    required int minute,
    tz.TZDateTime? now,
  }) {
    final current = now ?? tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, current.year, current.month, current.day, hour, minute);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    // Right weekday but the time already passed → jump a full week.
    if (!scheduled.isAfter(current)) {
      scheduled = scheduled.add(const Duration(days: 7));
    }
    return scheduled;
  }

  /// Next fire time for a bill reminder: the [dueDay] (clamped to the month's
  /// last day) at [hour]:[minute], moved [daysInAdvance] days earlier, rolling
  /// to next month (and year, across December) if that instant already passed.
  /// [now] is injectable so the rollover/clamp logic is unit-testable.
  @visibleForTesting
  static tz.TZDateTime nextBillDue({
    required int dueDay,
    required int hour,
    required int minute,
    required int daysInAdvance,
    tz.TZDateTime? now,
  }) {
    final current = now ?? tz.TZDateTime.now(tz.local);

    tz.TZDateTime calculateFor(int year, int month) {
      final lastDay = DateTime(year, month + 1, 0).day;
      final day = dueDay > lastDay ? lastDay : dueDay;
      final exactDate = tz.TZDateTime(tz.local, year, month, day, hour, minute);
      return exactDate.subtract(Duration(days: daysInAdvance));
    }

    var scheduled = calculateFor(current.year, current.month);
    if (!scheduled.isAfter(current)) {
      final nextMonth = current.month == 12 ? 1 : current.month + 1;
      final year = current.month == 12 ? current.year + 1 : current.year;
      scheduled = calculateFor(year, nextMonth);
    }
    return scheduled;
  }

  /// Next occurrence of [hour]:[minute], today if still ahead of [now],
  /// otherwise tomorrow. [now] is injectable for tests.
  @visibleForTesting
  static tz.TZDateTime nextTimeOfDay({
    required int hour,
    required int minute,
    tz.TZDateTime? now,
  }) {
    final current = now ?? tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, current.year, current.month, current.day, hour, minute);
    if (!scheduled.isAfter(current)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
