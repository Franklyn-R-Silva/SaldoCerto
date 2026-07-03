// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the one-time "make your first transaction" nudge — shown right
/// after the first-run tutorial ends — has already been offered.
///
/// State is `null` while the stored flag is still loading, `false` when the
/// nudge should still be offered (new user), and `true` once it has been shown.
final firstTransactionPromptProvider =
    NotifierProvider<FirstTransactionPromptController, bool?>(
        FirstTransactionPromptController.new);

class FirstTransactionPromptController extends Notifier<bool?> {
  static const _key = 'first_transaction_prompt_seen';

  @override
  bool? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(_key) ?? false;
  }

  /// Marks the first-transaction nudge as offered so it never repeats.
  Future<void> markSeen() async {
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}
