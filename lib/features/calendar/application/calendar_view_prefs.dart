// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// Whether the month grid in the financial calendar is collapsed, giving the
/// selected day's activity list the full screen height — handy on small phones
/// where the 6-row grid squeezes the list. A cosmetic view toggle persisted
/// per account, so one account's choice never carries over to another on a
/// shared device (see CLAUDE.md § "Account isolation"). Defaults to expanded.
class CalendarCollapsed extends Notifier<bool> {
  static const _base = 'calendar_collapsed';

  /// The SharedPreferences key for the current account, or null when signed out.
  String? _key;

  @override
  bool build() {
    // Re-key (and reload) on account change so the toggle resets to the new
    // account's own choice instead of inheriting the previous one's.
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return false;
    _load();
    return false;
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(key) ?? false;
    // Ignore a late load that resolved after the account changed.
    if (_key != key) return;
    if (value != state) state = value;
  }

  Future<void> toggle() async {
    state = !state;
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, state);
  }
}

final calendarCollapsedProvider = NotifierProvider<CalendarCollapsed, bool>(CalendarCollapsed.new);
