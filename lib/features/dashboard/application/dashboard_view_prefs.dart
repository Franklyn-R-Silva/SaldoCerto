// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// Whether the spending pie chart shows its category legend. When off, only the
/// donut is shown (tap a slice to read its detail), keeping the card compact.
/// Persisted per account so it never carries over to another account on a
/// shared device (see CLAUDE.md § "Account isolation"). Defaults to on.
class PieLegendPref extends Notifier<bool> {
  static const _base = 'dashboard_pie_show_legend';

  /// The SharedPreferences key for the current account, or null when signed out.
  String? _key;

  @override
  bool build() {
    // Re-key (and reload) on account change so the toggle resets to the new
    // account's own choice instead of inheriting the previous one's.
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return true;
    _load();
    return true;
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(key) ?? true;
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

final pieShowLegendProvider = NotifierProvider<PieLegendPref, bool>(PieLegendPref.new);
