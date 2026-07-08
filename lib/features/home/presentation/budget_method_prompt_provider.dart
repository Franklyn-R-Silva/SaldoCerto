// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../../../core/session/user_scoped_prefs.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Tracks whether the one-time "try the 50/30/20 method?" invite — offered once
/// to existing users after onboarding — has already been shown.
///
/// `null` while loading, `false` when it should still be shown, `true` once seen.
/// Scoped to the signed-in account so each account is invited independently on a
/// shared device (see CLAUDE.md § "Account isolation").
final budgetMethodPromptSeenProvider =
    NotifierProvider<BudgetMethodPromptController, bool?>(
        BudgetMethodPromptController.new);

class BudgetMethodPromptController extends Notifier<bool?> {
  static const _base = 'budget_method_prompt_seen';

  /// The SharedPreferences key for the current account, or null when signed out.
  String? _key;

  @override
  bool? build() {
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return null;
    _load();
    return null;
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(key) ?? false;
    if (_key != key) return;
    state = seen;
  }

  Future<void> markSeen() async {
    final key = _key;
    if (key == null) return;
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, true);
  }
}
