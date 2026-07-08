// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../../../core/session/user_scoped_prefs.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Tracks whether the one-time "make your first transaction" nudge — shown right
/// after the first-run tutorial ends — has already been offered.
///
/// State is `null` while the stored flag is still loading, `false` when the
/// nudge should still be offered (new user), and `true` once it has been shown.
/// Scoped to the signed-in account so each account gets its own onboarding on a
/// shared device (see CLAUDE.md § "Account isolation").
final firstTransactionPromptProvider =
    NotifierProvider<FirstTransactionPromptController, bool?>(
        FirstTransactionPromptController.new);

class FirstTransactionPromptController extends Notifier<bool?> {
  static const _base = 'first_transaction_prompt_seen';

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
    if (_key != key) return; // a newer account was selected mid-load
    state = seen;
  }

  /// Marks the first-transaction nudge as offered so it never repeats.
  Future<void> markSeen() async {
    final key = _key;
    if (key == null) return;
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, true);
  }
}
