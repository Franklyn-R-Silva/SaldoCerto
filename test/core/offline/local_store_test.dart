// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/outbox_op.dart';

/// Opens a fresh in-memory store for each test (ffi backend, no plugin).
Future<LocalStore> _open() =>
    LocalStore.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);

void main() {
  setUpAll(sqfliteFfiInit);

  const uid = 'user-1';

  group('records mirror', () {
    test('putRecord then allDocs round-trips the doc', () async {
      final store = await _open();
      await store.putRecord('categories', 'c1', uid, {'id': 'c1', 'name': 'Food'});
      final docs = await store.allDocs('categories', uid);
      expect(docs, [
        {'id': 'c1', 'name': 'Food'}
      ]);
      await store.close();
    });

    test('markDeleted hides the row from allDocs and doc()', () async {
      final store = await _open();
      await store.putRecord('categories', 'c1', uid, {'id': 'c1'});
      await store.markDeleted('categories', 'c1');
      expect(await store.allDocs('categories', uid), isEmpty);
      expect(await store.doc('categories', 'c1'), isNull);
      await store.close();
    });

    test('allDocs is scoped by user', () async {
      final store = await _open();
      await store.putRecord('categories', 'c1', uid, {'id': 'c1'});
      await store.putRecord('categories', 'c2', 'other', {'id': 'c2'});
      final docs = await store.allDocs('categories', uid);
      expect(docs.map((d) => d['id']), ['c1']);
      await store.close();
    });

    test('docsWhere filters by a column value', () async {
      final store = await _open();
      await store.putRecord('transactions', 't1', uid,
          {'id': 't1', 'installment_group': 'g1'});
      await store.putRecord('transactions', 't2', uid,
          {'id': 't2', 'installment_group': 'g1'});
      await store.putRecord('transactions', 't3', uid,
          {'id': 't3', 'installment_group': 'g2'});
      final group =
          await store.docsWhere('transactions', uid, 'installment_group', 'g1');
      expect(group.map((d) => d['id']).toSet(), {'t1', 't2'});
      await store.close();
    });
  });

  group('outbox queue', () {
    test('pendingOps returns ops in seq (enqueue) order', () async {
      final store = await _open();
      await store.enqueue('categories', OpKind.insert, 'c1', {'id': 'c1'});
      await store.enqueue('categories', OpKind.update, 'c1', {'name': 'x'});
      await store.enqueue('categories', OpKind.delete, 'c1', null);
      final ops = await store.pendingOps();
      expect(ops.map((o) => o.kind),
          [OpKind.insert, OpKind.update, OpKind.delete]);
      expect(await store.pendingCount(), 3);
      await store.close();
    });

    test('removeOp drops a single op', () async {
      final store = await _open();
      final seq = await store.enqueue('categories', OpKind.insert, 'c1', {'id': 'c1'});
      await store.removeOp(seq);
      expect(await store.pendingCount(), 0);
      await store.close();
    });

    test('pendingIds collects the affected ids for an entity', () async {
      final store = await _open();
      await store.enqueue('transactions', OpKind.insert, 't1', {'id': 't1'});
      await store.enqueue('transactions', OpKind.update, 't2', {'x': 1});
      expect(await store.pendingIds('transactions'), {'t1', 't2'});
      await store.close();
    });

    test('cancelPendingInsert drops an unsynced insert (+ later ops) and reports true',
        () async {
      final store = await _open();
      await store.enqueue('transactions', OpKind.insert, 't1', {'id': 't1'});
      await store.enqueue('transactions', OpKind.update, 't1', {'amount': 9});
      final cancelled = await store.cancelPendingInsert('transactions', 't1');
      expect(cancelled, isTrue);
      expect(await store.pendingCount(), 0);
      await store.close();
    });

    test('cancelPendingInsert returns false when only a synced update is queued',
        () async {
      final store = await _open();
      await store.enqueue('transactions', OpKind.update, 't1', {'amount': 9});
      expect(await store.cancelPendingInsert('transactions', 't1'), isFalse);
      // The update op is left intact.
      expect(await store.pendingCount(), 1);
      await store.close();
    });
  });

  group('replaceEntity (server pull reconciliation)', () {
    test('upserts server rows and drops locals the server no longer has',
        () async {
      final store = await _open();
      await store.putRecord('categories', 'stale', uid, {'id': 'stale'});
      await store.replaceEntity(
        'categories',
        uid,
        [
          {'id': 'srv1', 'name': 'A'},
          {'id': 'srv2', 'name': 'B'},
        ],
        idOf: (d) => d['id'] as String,
        protectedIds: {},
      );
      final ids = (await store.allDocs('categories', uid))
          .map((d) => d['id'])
          .toSet();
      expect(ids, {'srv1', 'srv2'});
      await store.close();
    });

    test('never drops a protected (pending) local row absent from the server',
        () async {
      final store = await _open();
      await store.putRecord('categories', 'localOnly', uid, {'id': 'localOnly'});
      await store.replaceEntity(
        'categories',
        uid,
        [
          {'id': 'srv1'}
        ],
        idOf: (d) => d['id'] as String,
        protectedIds: {'localOnly'},
      );
      final ids = (await store.allDocs('categories', uid))
          .map((d) => d['id'])
          .toSet();
      expect(ids, {'srv1', 'localOnly'});
      await store.close();
    });
  });

  test('wipe clears both records and outbox', () async {
    final store = await _open();
    await store.putRecord('categories', 'c1', uid, {'id': 'c1'});
    await store.enqueue('categories', OpKind.insert, 'c1', {'id': 'c1'});
    await store.wipe();
    expect(await store.allDocs('categories', uid), isEmpty);
    expect(await store.pendingCount(), 0);
    await store.close();
  });
}
