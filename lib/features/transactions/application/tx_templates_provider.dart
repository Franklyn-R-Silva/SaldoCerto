// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/transactions/domain/models/tx_template.dart';

/// The user's quick-entry favorites, persisted locally (SharedPreferences, one
/// JSON string per template). Device-local — not synced across devices, but
/// scoped to the signed-in account so favorites never bleed between accounts
/// sharing a device (see CLAUDE.md § "Account isolation").
class TxTemplates extends Notifier<List<TxTemplate>> {
  static const _base = 'tx_templates';

  /// The SharedPreferences key for the current account, or null when signed out.
  String? _key;

  @override
  List<TxTemplate> build() {
    // Re-key (and reload) whenever the signed-in account changes, so switching
    // accounts starts from that account's favorites — never the previous one's.
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return const [];
    _load();
    return const [];
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(key) ?? const [];
    final list = <TxTemplate>[];
    for (final s in raw) {
      try {
        list.add(TxTemplate.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {
        // Skip a corrupt entry rather than losing the whole list.
      }
    }
    // A late load must not clobber a newer account: bail if we were re-keyed
    // while awaiting SharedPreferences.
    if (_key != key) return;
    state = list;
  }

  Future<void> _persist() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(key, [for (final t in state) jsonEncode(t.toJson())]);
  }

  Future<void> add(TxTemplate template) async {
    state = [...state, template];
    await _persist();
  }

  Future<void> remove(String id) async {
    state = [
      for (final t in state)
        if (t.id != id) t,
    ];
    await _persist();
  }
}

final txTemplatesProvider = NotifierProvider<TxTemplates, List<TxTemplate>>(TxTemplates.new);
