// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the one-time plans page — offered once right after onboarding
/// (after the first-transaction nudge) — has already been shown.
///
/// `null` while loading, `false` when it should still be shown, `true` once seen.
final plansIntroSeenProvider =
    NotifierProvider<PlansIntroController, bool?>(PlansIntroController.new);

class PlansIntroController extends Notifier<bool?> {
  static const _key = 'plans_intro_seen';

  @override
  bool? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  Future<void> markSeen() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
