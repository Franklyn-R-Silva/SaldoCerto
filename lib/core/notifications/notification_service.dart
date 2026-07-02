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
  Future<void> showTestNotification() async {
    if (kIsWeb || !_ready) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'test_channel',
        'Testes e Alertas do Sistema',
        channelDescription: 'Canal para teste instantâneo de notificações',
        importance: Importance.max,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      id: 999999,
      title: '🔔 Teste SaldoCerto',
      body: 'Suas notificações estão ativas e funcionando perfeitamente!',
      notificationDetails: details,
    );
  }

  /// Immediate alert fired when a category's spending passes its budget limit.
  Future<void> showBudgetAlert({
    required String categoryName,
    required double spent,
    required double limit,
  }) async {
    if (kIsWeb || !_ready) return;
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'budget_alerts',
        'Alertas de Orçamento',
        channelDescription:
            'Avisa quando uma categoria ultrapassa o limite do mês',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );
    await _plugin.show(
      // Stable per-category id so re-alerts replace the previous one.
      id: 700000 + (categoryName.hashCode & 0xffff),
      title: 'Orçamento estourado: $categoryName',
      body: 'Você gastou ${Formatters.money(spent)} de '
          '${Formatters.money(limit)} em $categoryName neste mês.',
      notificationDetails: details,
    );
  }

  /// Reschedules all alerts based on user preferences.
  Future<void> scheduleAll({
    required List<RecurringBill> bills,
    required NotificationPreferences prefs,
  }) async {
    if (kIsWeb || !_ready) return;
    await _plugin.cancelAll();
    if (!prefs.enabled) return;

    const billsDetails = NotificationDetails(
      android: AndroidNotificationDetails(
        'bills',
        'Contas fixas',
        channelDescription: 'Lembretes de vencimento das contas fixas',
        importance: Importance.high,
        priority: Priority.high,
      ),
      iOS: DarwinNotificationDetails(),
    );

    // 1. Schedule bills reminders
    for (final b in bills.where((b) => b.active)) {
      final when = _nextBillDue(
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
          ? 'vence hoje (dia ${b.dueDay})'
          : 'vence em ${prefs.daysInAdvance} dia(s) (dia ${b.dueDay})';

      await _plugin.zonedSchedule(
        id: b.id.hashCode & 0x7fffffff,
        title: 'Lembrete: ${b.name}',
        body: '${b.name} $advanceText — ${Formatters.money(b.amount)}',
        scheduledDate: when,
        notificationDetails: billsDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents:
            b.isPeriod ? null : DateTimeComponents.dayOfMonthAndTime,
      );
    }

    // 2. Schedule daily financial summary if enabled
    if (prefs.dailySummaryEnabled) {
      final dailyWhen = _nextTimeOfDay(
        hour: prefs.dailySummaryHour,
        minute: prefs.dailySummaryMinute,
      );

      const dailyDetails = NotificationDetails(
        android: AndroidNotificationDetails(
          'daily_summary',
          'Lembrete Diário',
          channelDescription: 'Lembrete diário para registro de gastos',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
        iOS: DarwinNotificationDetails(),
      );

      await _plugin.zonedSchedule(
        id: 888888,
        title: '📊 Resumo SaldoCerto',
        body: 'Que tal separar 1 minuto para registrar seus gastos de hoje?',
        scheduledDate: dailyWhen,
        notificationDetails: dailyDetails,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }

  tz.TZDateTime _nextBillDue({
    required int dueDay,
    required int hour,
    required int minute,
    required int daysInAdvance,
  }) {
    final now = tz.TZDateTime.now(tz.local);

    tz.TZDateTime calculateFor(int year, int month) {
      final lastDay = DateTime(year, month + 1, 0).day;
      final day = dueDay > lastDay ? lastDay : dueDay;
      final exactDate = tz.TZDateTime(tz.local, year, month, day, hour, minute);
      return exactDate.subtract(Duration(days: daysInAdvance));
    }

    var scheduled = calculateFor(now.year, now.month);
    if (!scheduled.isAfter(now)) {
      final nextMonth = now.month == 12 ? 1 : now.month + 1;
      final year = now.month == 12 ? now.year + 1 : now.year;
      scheduled = calculateFor(year, nextMonth);
    }
    return scheduled;
  }

  tz.TZDateTime _nextTimeOfDay({required int hour, required int minute}) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled =
        tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (!scheduled.isAfter(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
