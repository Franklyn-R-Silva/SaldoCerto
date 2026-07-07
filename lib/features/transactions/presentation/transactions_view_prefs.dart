// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The transactions list has a single display mode with two mutually exclusive
/// looks — exactly one is always active:
///  * full text (default) — cards show their full title/subtitle and tag chips;
///  * hide tags — a compact look that truncates each card to one line and drops
///    the per-transaction tag chips.
///
/// Persisted as one bool (true = hide-tags/compact, false = full text), mirroring
/// the privacy toggle. The pair can never be both on or both off.
class TxDisplayMode extends Notifier<bool> {
  static const _key = 'tx_hide_tags_mode';

  @override
  bool build() {
    _load();
    return false; // full text by default
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_key) ?? false;
    if (value != state) state = value;
  }

  /// [hideTags] true → compact look with tags hidden; false → full text + tags.
  Future<void> set(bool hideTags) async {
    if (hideTags == state) return;
    state = hideTags;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, hideTags);
  }
}

/// Whether the transactions list hides tags and uses the compact look. When
/// false (the default) cards show full text and their tag chips.
final txHideTagsProvider =
    NotifierProvider<TxDisplayMode, bool>(TxDisplayMode.new);
