// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Manages privacy mode (hiding balances and sensitive numbers across the app).
final privacyProvider = NotifierProvider<PrivacyController, bool>(PrivacyController.new);

class PrivacyController extends Notifier<bool> {
  static const _key = 'privacy_hide_balance';

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final hidden = prefs.getBool(_key) ?? false;
    if (hidden != state) state = hidden;
  }

  Future<void> toggle() async {
    final next = !state;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, next);
  }
}
