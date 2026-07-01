// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

// Project imports:
import '../../features/recurring/domain/recurring_bill.dart';
import '../formatting/formatters.dart';
import '../logging/app_logger.dart';

/// Local notifications for recurring-bill due dates. No-op on web.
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
    final i = await iOS?.requestPermissions(alert: true, badge: true, sound: true);
    return (a ?? i ?? true);
  }

  Future<void> cancelAll() async {
    if (kIsWeb || !_ready) return;
    await _plugin.cancelAll();
  }

  /// Reschedules a monthly reminder for every non-paused bill on its due day.
  Future<void> scheduleForBills(List<RecurringBill> bills) async {
    if (kIsWeb || !_ready) return;
    await _plugin.cancelAll();

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'bills',
        'Contas fixas',
        channelDescription: 'Lembretes de vencimento das contas fixas',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
      iOS: DarwinNotificationDetails(),
    );

    for (final b in bills.where((b) => b.active)) {
      await _plugin.zonedSchedule(
        id: b.id.hashCode & 0x7fffffff,
        title: 'Conta a vencer',
        body: '${b.name} vence dia ${b.dueDay} — ${Formatters.money(b.amount)}',
        scheduledDate: _nextDue(b.dueDay),
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfMonthAndTime,
      );
    }
  }

  /// Next occurrence of [dueDay] at 09:00 local time (clamped to month length).
  tz.TZDateTime _nextDue(int dueDay) {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime forMonth(int year, int month) {
      final lastDay = DateTime(year, month + 1, 0).day;
      final day = dueDay > lastDay ? lastDay : dueDay;
      return tz.TZDateTime(tz.local, year, month, day, 9);
    }

    var scheduled = forMonth(now.year, now.month);
    if (!scheduled.isAfter(now)) {
      final nextMonth = now.month == 12 ? 1 : now.month + 1;
      final year = now.month == 12 ? now.year + 1 : now.year;
      scheduled = forMonth(year, nextMonth);
    }
    return scheduled;
  }
}
