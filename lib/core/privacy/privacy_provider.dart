// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// Manages privacy mode (hiding balances and sensitive numbers across the app).
final privacyProvider = NotifierProvider<PrivacyController, bool>(PrivacyController.new);

class PrivacyController extends Notifier<bool> {
  static const _base = 'privacy_hide_balance';

  /// The SharedPreferences key for the current account, or null when signed out.
  String? _key;

  @override
  bool build() {
    // Scoped to the signed-in account (re-keyed on account change) so account
    // A's "hide balance" choice never bleeds to B on a shared device — see
    // CLAUDE.md § "Account isolation".
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return false;
    _load();
    return false;
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final hidden = prefs.getBool(key) ?? false;
    // Ignore a late load that resolved after the account changed.
    if (_key != key) return;
    if (hidden != state) state = hidden;
  }

  Future<void> toggle() async {
    final key = _key;
    if (key == null) return;
    final next = !state;
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, next);
  }
}
