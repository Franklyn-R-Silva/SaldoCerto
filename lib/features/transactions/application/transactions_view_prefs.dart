// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// The transactions list has a single display mode with two mutually exclusive
/// looks — exactly one is always active:
///  * full text (default) — cards show their full title/subtitle and tag chips;
///  * hide tags — a compact look that truncates each card to one line and drops
///    the per-transaction tag chips.
///
/// Persisted as one bool (true = hide-tags/compact, false = full text), scoped
/// per account so one account's choice never carries over to another on a shared
/// device (see CLAUDE.md § "Account isolation"). The pair can never be both on
/// or both off.
class TxDisplayMode extends Notifier<bool> {
  static const _base = 'tx_hide_tags_mode';

  /// The SharedPreferences key for the current account, or null when signed out.
  String? _key;

  @override
  bool build() {
    // Re-key (and reload) on account change so the look resets to the new
    // account's own choice instead of inheriting the previous one's.
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return false; // full text by default
    _load();
    return false;
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(key) ?? false;
    // Ignore a late load that resolved after the account changed.
    if (_key != key) return;
    if (value != state) state = value;
  }

  /// [hideTags] true → compact look with tags hidden; false → full text + tags.
  Future<void> set(bool hideTags) async {
    if (hideTags == state) return;
    state = hideTags;
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, hideTags);
  }
}

/// Whether the transactions list hides tags and uses the compact look. When
/// false (the default) cards show full text and their tag chips.
final txHideTagsProvider = NotifierProvider<TxDisplayMode, bool>(TxDisplayMode.new);
