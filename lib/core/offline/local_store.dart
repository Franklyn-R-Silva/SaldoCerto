// Dart imports:
import 'dart:convert';

// Package imports:
import 'package:sqflite/sqflite.dart';

// Project imports:
import '../logging/app_logger.dart';
import 'outbox_op.dart';

/// On-device SQLite mirror of the user's Supabase data plus a mutation queue.
///
/// Rather than a typed table per entity, this is a generic *document store*:
/// each row of every Supabase table is kept as a JSON `doc` under
/// `(entity, id)`, reusing the domain models' existing `fromMap`. That keeps
/// the offline layer schema-agnostic — the same code mirrors `transactions`,
/// `categories`, `accounts`, etc.
///
/// Two tables:
///  * `records(entity, id, user_id, doc, deleted)` — the local mirror; `deleted`
///    marks a row removed offline but not yet pushed (a tombstone).
///  * `outbox(seq, entity, op, id, payload)` — pending mutations, replayed in
///    `seq` order on reconnect.
///
/// This class is I/O only. It is never used on web (SQLite has no web backend);
/// callers gate on `kIsWeb`.
class LocalStore {
  LocalStore._(this._db);

  final Database _db;

  static const _dbName = 'saldocerto_offline.db';

  /// Opens (creating if needed) the offline database.
  ///
  /// Production passes nothing and uses the sqflite plugin at the platform
  /// databases path. Tests inject an in-memory [factory] (sqflite_common_ffi)
  /// and optional [path] so the schema can be exercised without the plugin.
  static Future<LocalStore> open({DatabaseFactory? factory, String? path}) async {
    final Database db;
    if (factory != null) {
      db = await factory.openDatabase(
        path ?? inMemoryDatabasePath,
        options: OpenDatabaseOptions(version: 1, onCreate: _onCreate),
      );
    } else {
      final dir = await getDatabasesPath();
      db = await openDatabase('$dir/$_dbName', version: 1, onCreate: _onCreate);
    }
    return LocalStore._(db);
  }

  static Future<void> _onCreate(Database db, int _) async {
    await db.execute('''
      CREATE TABLE records (
        entity  TEXT NOT NULL,
        id      TEXT NOT NULL,
        user_id TEXT NOT NULL,
        doc     TEXT NOT NULL,
        deleted INTEGER NOT NULL DEFAULT 0,
        PRIMARY KEY (entity, id)
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_records_entity_user ON records(entity, user_id)');
    await db.execute('''
      CREATE TABLE outbox (
        seq     INTEGER PRIMARY KEY AUTOINCREMENT,
        entity  TEXT NOT NULL,
        op      TEXT NOT NULL,
        id      TEXT NOT NULL,
        payload TEXT
      )
    ''');
  }

  // ---------------------------------------------------------------------------
  // Records (the local mirror)
  // ---------------------------------------------------------------------------

  /// Inserts or replaces a single mirrored row (clears any tombstone).
  Future<void> putRecord(
      String entity, String id, String userId, Map<String, dynamic> doc) async {
    await _db.insert(
      'records',
      {
        'entity': entity,
        'id': id,
        'user_id': userId,
        'doc': jsonEncode(doc),
        'deleted': 0,
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Batch upsert (used when a server fetch refreshes the mirror).
  Future<void> putRecords(
      String entity, String userId, List<Map<String, dynamic>> docs,
      {required String Function(Map<String, dynamic>) idOf}) async {
    final batch = _db.batch();
    for (final doc in docs) {
      batch.insert(
        'records',
        {
          'entity': entity,
          'id': idOf(doc),
          'user_id': userId,
          'doc': jsonEncode(doc),
          'deleted': 0,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  /// Marks a row deleted locally (a tombstone kept until the delete is pushed).
  Future<void> markDeleted(String entity, String id) async {
    await _db.update(
      'records',
      {'deleted': 1},
      where: 'entity = ? AND id = ?',
      whereArgs: [entity, id],
    );
  }

  /// Physically removes a mirrored row (used by sync reconciliation).
  Future<void> removeRecord(String entity, String id) async {
    await _db.delete('records',
        where: 'entity = ? AND id = ?', whereArgs: [entity, id]);
  }

  /// All non-deleted docs of [entity] for [userId], as decoded maps.
  Future<List<Map<String, dynamic>>> allDocs(
      String entity, String userId) async {
    final rows = await _db.query(
      'records',
      columns: ['doc'],
      where: 'entity = ? AND user_id = ? AND deleted = 0',
      whereArgs: [entity, userId],
    );
    return rows
        .map((r) => jsonDecode(r['doc'] as String) as Map<String, dynamic>)
        .toList();
  }

  /// The stored doc for a single `(entity, id)`, or null if absent (or a
  /// tombstone). Used to merge a partial update into the mirror while offline.
  Future<Map<String, dynamic>?> doc(String entity, String id) async {
    final rows = await _db.query(
      'records',
      columns: ['doc'],
      where: 'entity = ? AND id = ? AND deleted = 0',
      whereArgs: [entity, id],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return jsonDecode(rows.first['doc'] as String) as Map<String, dynamic>;
  }

  /// Docs of [entity] for [userId] whose [column] equals [value] (used to expand
  /// a group delete — installments/transfers — into the affected row ids while
  /// offline).
  Future<List<Map<String, dynamic>>> docsWhere(
      String entity, String userId, String column, Object? value) async {
    final docs = await allDocs(entity, userId);
    return docs.where((d) => d[column] == value).toList();
  }

  /// Replaces the whole local mirror of [entity] with the authoritative
  /// [serverDocs], but never drops a row still referenced by a pending op
  /// (a local insert/update not yet pushed) — that would lose unsynced data.
  Future<void> replaceEntity(
    String entity,
    String userId,
    List<Map<String, dynamic>> serverDocs, {
    required String Function(Map<String, dynamic>) idOf,
    required Set<String> protectedIds,
  }) async {
    await _db.transaction((txn) async {
      final serverIds = serverDocs.map(idOf).toSet();
      // Upsert every server row.
      for (final doc in serverDocs) {
        await txn.insert(
          'records',
          {
            'entity': entity,
            'id': idOf(doc),
            'user_id': userId,
            'doc': jsonEncode(doc),
            'deleted': 0,
          },
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      // Drop local rows the server no longer has, unless they're pending.
      final existing = await txn.query('records',
          columns: ['id'],
          where: 'entity = ? AND user_id = ?',
          whereArgs: [entity, userId]);
      for (final row in existing) {
        final id = row['id'] as String;
        if (!serverIds.contains(id) && !protectedIds.contains(id)) {
          await txn.delete('records',
              where: 'entity = ? AND id = ?', whereArgs: [entity, id]);
        }
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Outbox (the mutation queue)
  // ---------------------------------------------------------------------------

  /// Appends a mutation; returns its assigned [OutboxOp.seq].
  Future<int> enqueue(String entity, OpKind kind, String id,
      Map<String, dynamic>? payload) async {
    return _db.insert('outbox', {
      'entity': entity,
      'op': kind.wire,
      'id': id,
      'payload': payload == null ? null : jsonEncode(payload),
    });
  }

  /// All queued ops, oldest first.
  Future<List<OutboxOp>> pendingOps() async {
    final rows = await _db.query('outbox', orderBy: 'seq ASC');
    return rows.map(_rowToOp).toList();
  }

  Future<int> pendingCount() async {
    final rows =
        await _db.rawQuery('SELECT COUNT(*) AS c FROM outbox');
    return (rows.first['c'] as int?) ?? 0;
  }

  /// Ids of [entity] referenced by any queued op (protected during a pull).
  Future<Set<String>> pendingIds(String entity) async {
    final rows = await _db.query('outbox',
        columns: ['id'], where: 'entity = ?', whereArgs: [entity]);
    return rows.map((r) => r['id'] as String).toSet();
  }

  Future<void> removeOp(int seq) async {
    await _db.delete('outbox', where: 'seq = ?', whereArgs: [seq]);
  }

  /// If [id] on [entity] still has a queued *insert* that never reached the
  /// server, delete it (and any later update to the same row) and report true —
  /// the caller then skips enqueuing a delete, since the row never existed
  /// server-side. Returns false when there is a synced row to delete remotely.
  Future<bool> cancelPendingInsert(String entity, String id) async {
    final inserts = await _db.query('outbox',
        columns: ['seq'],
        where: 'entity = ? AND id = ? AND op = ?',
        whereArgs: [entity, id, OpKind.insert.wire]);
    if (inserts.isEmpty) return false;
    await _db.delete('outbox',
        where: 'entity = ? AND id = ?', whereArgs: [entity, id]);
    return true;
  }

  OutboxOp _rowToOp(Map<String, dynamic> row) {
    final rawPayload = row['payload'] as String?;
    return OutboxOp(
      seq: row['seq'] as int,
      entity: row['entity'] as String,
      kind: OpKindName.fromWire(row['op'] as String),
      id: row['id'] as String,
      payload: rawPayload == null
          ? null
          : jsonDecode(rawPayload) as Map<String, dynamic>,
    );
  }

  // ---------------------------------------------------------------------------
  // Lifecycle
  // ---------------------------------------------------------------------------

  /// Wipes all local data (called on sign-out so accounts never bleed together).
  Future<void> wipe() async {
    try {
      await _db.delete('records');
      await _db.delete('outbox');
    } catch (e) {
      log.w('Falha ao limpar cache offline: $e');
    }
  }

  Future<void> close() => _db.close();
}
