// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether the one-time "try the 50/30/20 method?" invite — offered once
/// to existing users after onboarding — has already been shown.
///
/// `null` while loading, `false` when it should still be shown, `true` once seen.
final budgetMethodPromptSeenProvider =
    NotifierProvider<BudgetMethodPromptController, bool?>(
        BudgetMethodPromptController.new);

class BudgetMethodPromptController extends Notifier<bool?> {
  static const _key = 'budget_method_prompt_seen';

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
