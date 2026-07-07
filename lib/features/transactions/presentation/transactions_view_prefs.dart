// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A single persisted on/off view preference for the transactions list. Loads
/// its value from [SharedPreferences] on first read and writes back on toggle,
/// mirroring the privacy toggle pattern.
class _PersistedFlag extends Notifier<bool> {
  _PersistedFlag(this._key);

  final String _key;

  @override
  bool build() {
    _load();
    return false;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getBool(_key) ?? false;
    if (value != state) state = value;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, state);
  }
}

/// When true, the per-transaction tag chips are hidden from the list (declutter).
final txHideTagsProvider = NotifierProvider<_PersistedFlag, bool>(
    () => _PersistedFlag('tx_hide_tags'));

/// When true, transaction cards show their full text; when false (default) each
/// card's title and subtitle are truncated to one line (the compact look).
final txExpandCardsProvider = NotifierProvider<_PersistedFlag, bool>(
    () => _PersistedFlag('tx_expand_cards'));
