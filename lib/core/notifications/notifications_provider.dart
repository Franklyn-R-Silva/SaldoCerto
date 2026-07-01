// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../../features/recurring/presentation/recurring_controller.dart';
import 'notification_service.dart';

/// Whether bill-due reminders are enabled, persisted with SharedPreferences.
final notificationsEnabledProvider =
    NotifierProvider<NotificationsController, bool>(
        NotificationsController.new);

class NotificationsController extends Notifier<bool> {
  static const _key = 'notifications_enabled';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool(_key) ?? false;
    if (enabled != state) state = enabled;
    if (enabled) await _reschedule();
  }

  /// Turns reminders on (asks permission, schedules) or off (cancels all).
  Future<bool> setEnabled(bool value) async {
    if (value) {
      final granted = await NotificationService.instance.requestPermission();
      if (!granted) return false;
      await _reschedule();
    } else {
      await NotificationService.instance.cancelAll();
    }
    state = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, value);
    return true;
  }

  /// Re-schedules reminders from the current bills (call after bills change).
  Future<void> rescheduleIfEnabled() async {
    if (state) await _reschedule();
  }

  Future<void> _reschedule() async {
    final bills = ref.read(recurringControllerProvider).asData?.value ?? [];
    await NotificationService.instance.scheduleForBills(bills);
  }
}
