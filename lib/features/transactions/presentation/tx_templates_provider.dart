// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../domain/tx_template.dart';

/// The user's quick-entry favorites, persisted locally (SharedPreferences, one
/// JSON string per template). Device-local — not synced across devices.
class TxTemplates extends Notifier<List<TxTemplate>> {
  static const _key = 'tx_templates';

  @override
  List<TxTemplate> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    final list = <TxTemplate>[];
    for (final s in raw) {
      try {
        list.add(TxTemplate.fromJson(jsonDecode(s) as Map<String, dynamic>));
      } catch (_) {
        // Skip a corrupt entry rather than losing the whole list.
      }
    }
    state = list;
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
        _key, [for (final t in state) jsonEncode(t.toJson())]);
  }

  Future<void> add(TxTemplate template) async {
    state = [...state, template];
    await _persist();
  }

  Future<void> remove(String id) async {
    state = [for (final t in state) if (t.id != id) t];
    await _persist();
  }
}

final txTemplatesProvider =
    NotifierProvider<TxTemplates, List<TxTemplate>>(TxTemplates.new);
