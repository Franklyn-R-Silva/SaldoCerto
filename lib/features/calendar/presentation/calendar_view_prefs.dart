// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether the month grid in the financial calendar is collapsed, giving the
/// selected day's activity list the full screen height — handy on small phones
/// where the 6-row grid squeezes the list. A cosmetic view toggle persisted
/// like the pie-legend / compact-list ones (device-local; defaults to expanded).
class CalendarCollapsed extends Notifier<bool> {
  static const _key = 'calendar_collapsed';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_key) ?? false;
    if (value != state) state = value;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }
}

final calendarCollapsedProvider =
    NotifierProvider<CalendarCollapsed, bool>(CalendarCollapsed.new);
