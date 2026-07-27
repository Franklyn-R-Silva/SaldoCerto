// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// A one-time boolean flag persisted per-account in SharedPreferences — the
/// shared base for every "shown once, then never again" onboarding nudge.
///
/// State is `null` while loading, `false` when the action is still pending, and
/// `true` once done. Two invariants it guarantees for free, so each nudge no
/// longer re-implements (and mis-implements) them:
///
///  * **Account isolation** — the key is scoped to the signed-in user id and
///    re-keyed on account change, so a nudge never bleeds between accounts on a
///    shared device (see CLAUDE.md § "Account isolation").
///  * **No "loading looks like seen"** — callers must await [ensureLoaded]
///    before deciding to skip a nudge; reading the raw `null` loading state as
///    "already seen" was a real bug (a new user could miss a nudge if the tour
///    ended before the async read finished).
abstract class AccountScopedFlag extends Notifier<bool?> {
  /// The un-scoped SharedPreferences key; combined with the user id at runtime.
  String get baseKey;

  /// The scoped key for the current account, or null when signed out.
  String? _key;

  /// The in-flight (or completed) load for the current account.
  Future<bool>? _loading;

  @override
  bool? build() {
    _key = userScopedKey(baseKey, ref.watch(authUserIdProvider));
    _loading = null;
    if (_key == null) return null;
    _loading = _load();
    return null;
  }

  Future<bool> _load() async {
    final key = _key;
    if (key == null) return false;
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool(key) ?? false;
    // Bail if a newer account was selected while we awaited the read.
    if (_key != key) return state ?? false;
    state = seen;
    return seen;
  }

  /// Resolves to the persisted value once loaded — so callers never act on the
  /// `null` loading state. Returns whether the flag is already set.
  Future<bool> ensureLoaded() => _loading ??= _load();

  /// Marks the flag set so its nudge never shows again for this account.
  Future<void> markSeen() async {
    final key = _key;
    if (key == null) return;
    state = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, true);
  }
}
