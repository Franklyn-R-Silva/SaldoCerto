// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/offline/local_store.dart';
import '../../../core/offline/offline_entities.dart';
import '../../../core/offline/sync_engine.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Exports every mirrored table to a single JSON file (a full local backup) and
/// restores one back by upserting into the current account. Reuses the offline
/// mirror ([LocalStore.allDocs]) as the source of truth, so no schema change is
/// needed. Restore is an upsert by primary key, so it is idempotent and merges
/// (rather than duplicating) when a row already exists.
class BackupService {
  BackupService(this._store, this._client);

  final LocalStore? _store;
  final SupabaseClient _client;

  String get _uid => requireUserId(_client);

  Future<Map<String, List<Map<String, dynamic>>>> _collect() async {
    final store = _store;
    final data = <String, List<Map<String, dynamic>>>{};
    for (final e in kOfflineEntities) {
      // Prefer the local mirror; fall back to the server (e.g. web has no store).
      try {
        final rows = store != null
            ? await store.allDocs(e.table, _uid)
            : (await _client.from(e.table).select().eq(e.userColumn, _uid))
                .cast<Map<String, dynamic>>();
        data[e.table] = rows;
      } catch (err, st) {
        throw mapError(err, st);
      }
    }
    return data;
  }

  /// Serializes the whole dataset to pretty JSON with a small metadata header.
  Future<String> buildJson() async {
    final payload = <String, dynamic>{
      'meta': {
        'app': 'SaldoCerto',
        'schema': 1,
        'exportedAt': DateTime.now().toIso8601String(),
        'user': _uid,
      },
      'data': await _collect(),
    };
    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Returns the total number of rows in the collected dataset (0 = nothing).
  Future<int> rowCount() async {
    final data = await _collect();
    return data.values.fold<int>(0, (sum, rows) => sum + rows.length);
  }

  /// Writes the backup to a temp file and opens the system share sheet.
  Future<void> exportAndShare({required String shareText}) async {
    final json = await buildJson();
    final stamp = DateTime.now()
        .toIso8601String()
        .replaceAll(RegExp(r'[:.]'), '-');
    final fileName = 'saldocerto_backup_$stamp.json';

    final XFile file;
    if (kIsWeb) {
      file = XFile.fromData(
        Uint8List.fromList(utf8.encode(json)),
        name: fileName,
        mimeType: 'application/json',
      );
    } else {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/$fileName';
      await File(path).writeAsString(json);
      file = XFile(path, mimeType: 'application/json', name: fileName);
    }
    await SharePlus.instance.share(ShareParams(files: [file], text: shareText));
  }

  /// Restores [content] into the current account (upsert by id, rewriting each
  /// row's owner to the current user). Returns the number of rows written.
  /// Requires a network connection. Throws [FormatException] on a bad file.
  Future<int> importJson(String content) async {
    final decoded = jsonDecode(content);
    if (decoded is! Map || decoded['data'] is! Map) {
      throw const FormatException('Invalid backup file');
    }
    final data = (decoded['data'] as Map).cast<String, dynamic>();

    var total = 0;
    // kOfflineEntities is in FK-safe order (categories/accounts before txs).
    for (final e in kOfflineEntities) {
      final raw = data[e.table];
      if (raw is! List || raw.isEmpty) continue;
      final rows = [
        for (final r in raw)
          if (r is Map)
            {...r.cast<String, dynamic>(), e.userColumn: _uid},
      ];
      if (rows.isEmpty) continue;
      try {
        await _client.from(e.table).upsert(rows);
      } catch (err, st) {
        throw mapError(err, st);
      }
      total += rows.length;
    }
    return total;
  }
}

final backupServiceProvider = Provider<BackupService>((ref) {
  return BackupService(
      ref.watch(localStoreProvider), ref.watch(supabaseClientProvider));
});
