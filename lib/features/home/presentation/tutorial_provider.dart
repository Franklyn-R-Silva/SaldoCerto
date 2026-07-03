// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the first-run interactive tutorial has been shown.
///
/// State is `null` while the stored flag is still loading, `false` when the
/// tour should run (new user or an explicit replay), and `true` once seen.
/// Consumers should react to the `false` value to start the showcase.
final tutorialSeenProvider =
    NotifierProvider<TutorialSeenController, bool?>(TutorialSeenController.new);

class TutorialSeenController extends Notifier<bool?> {
  static const _key = 'tutorial_seen';

  @override
  bool? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  /// Marks the tutorial as seen so it does not auto-start again.
  Future<void> markSeen() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }

  /// Re-arms the tutorial (used by the "watch again" option in Settings).
  Future<void> reset() async {
    state = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, false);
  }
}
