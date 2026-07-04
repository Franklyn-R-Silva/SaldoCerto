// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'app_theme.dart';

/// Preset accent (seed) colors a Pro user can pick from. The first is the
/// default brand green.
const kAccentColors = <int>[
  0xFF1E8E5A, // green (default)
  0xFF2563EB, // blue
  0xFF7C3AED, // purple
  0xFFDB2777, // pink
  0xFFEA580C, // orange
  0xFF0891B2, // teal
  0xFFC9A227, // gold
];

/// The app's accent (seed) color, driving the whole Material color scheme.
/// Persisted locally. Only Pro users can change it (the UI gates that); a
/// non-Pro user simply keeps the default.
final accentColorProvider =
    NotifierProvider<AccentColorController, Color>(AccentColorController.new);

class AccentColorController extends Notifier<Color> {
  static const _key = 'accent_color';

  @override
  Color build() {
    _load();
    return AppColors.seed;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(_key);
    if (value != null) state = Color(value);
  }

  Future<void> setColor(Color color) async {
    state = color;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, color.toARGB32());
  }

  Future<void> reset() async {
    state = AppColors.seed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }
}
