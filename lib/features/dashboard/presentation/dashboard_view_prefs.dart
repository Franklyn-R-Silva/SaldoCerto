// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Whether the spending pie chart shows its category legend. When off, only the
/// donut is shown (tap a slice to read its detail), keeping the card compact.
/// Persisted like the privacy toggle; defaults to on.
class PieLegendPref extends Notifier<bool> {
  static const _key = 'dashboard_pie_show_legend';

  @override
  bool build() {
    _load();
    return true;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_key) ?? true;
    if (value != state) state = value;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }
}

final pieShowLegendProvider =
    NotifierProvider<PieLegendPref, bool>(PieLegendPref.new);
