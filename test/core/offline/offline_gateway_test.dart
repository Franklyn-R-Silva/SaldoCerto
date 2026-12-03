// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/failure.dart';
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/offline_gateway.dart';
import 'package:saldocerto/core/offline/outbox_op.dart';

class _MockClient extends Mock implements SupabaseClient {}

/// Maps stay maps: the tests assert on raw docs, so `fromMap` is identity.
Map<String, dynamic> _identity(Map<String, dynamic> m) => m;
String _idOf(Map<String, dynamic> m) => m['id'] as String;

void main() {
  setUpAll(sqfliteFfiInit);

  const uid = 'user-1';
  late LocalStore store;
  late SupabaseClient client;

  Future<LocalStore> openStore() =>
      LocalStore.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);

  setUp(() async {
    store = await openStore();
    client = _MockClient();
  });

  tearDown(() => store.close());

  // The client must never be touched on the offline / network-failure paths.
  void expectClientUntouched() => verifyZeroInteractions(client);

  group('readList', () {
    test('online success caches every row and returns them', () async {
      final gw = OfflineGateway(client, store, online: true);
      final result = await gw.readList<Map<String, dynamic>>(
        entity: 'categories',
        userId: uid,
        remote: () async => [
          {'id': 'c1', 'name': 'A'},
          {'id': 'c2', 'name': 'B'},
        ],
        cached: () async => const [],
        fromMap: _identity,
        idOf: _idOf,
      );
      expect(result.map(_idOf), ['c1', 'c2']);
      // Mirror was warmed.
      final cached = await store.allDocs('categories', uid);
      expect(cached.map((d) => d['id']).toSet(), {'c1', 'c2'});
    });

    test('serves cache on a network failure', () async {
      final gw = OfflineGateway(client, store, online: true);
      final result = await gw.readList<Map<String, dynamic>>(
        entity: 'categories',
        userId: uid,
        remote: () async => throw const NetworkFailure(),
        cached: () async => [
          {'id': 'cached'}
        ],
        fromMap: _identity,
        idOf: _idOf,
      );
      expect(result.single['id'], 'cached');
      expectClientUntouched();
    });

    test('rethrows a non-network failure instead of masking with cache',
        () async {
      final gw = OfflineGateway(client, store, online: true);
      expect(
        () => gw.readList<Map<String, dynamic>>(
          entity: 'categories',
          userId: uid,
          remote: () async => throw const UnknownFailure(),
          cached: () async => [
            {'id': 'cached'}
          ],
          fromMap: _identity,
          idOf: _idOf,
        ),
        throwsA(isA<Failure>()),
      );
    });
  });

  group('readOne', () {
    test('falls back to the cached doc on network failure', () async {
      await store.putRecord('profiles', uid, uid, {'id': uid, 'salary': 10});
      final gw = OfflineGateway(client, store, online: true);
      final row = await gw.readOne<Map<String, dynamic>>(
        entity: 'profiles',
        userId: uid,
        id: uid,
        remote: () async => throw const NetworkFailure(),
        fromMap: _identity,
      );
      expect(row['salary'], 10);
      expectClientUntouched();
    });

    test('rethrows when offline and nothing is cached', () async {
      final gw = OfflineGateway(client, store, online: true);
      expect(
        () => gw.readOne<Map<String, dynamic>>(
          entity: 'profiles',
          userId: uid,
          id: uid,
          remote: () async => throw const NetworkFailure(),
          fromMap: _identity,
        ),
        throwsA(isA<Failure>()),
      );
    });
  });

  group('writes while offline', () {
    test('insert stamps an id, mirrors the row and queues an insert op',
        () async {
      final gw = OfflineGateway(client, store, online: false);
      final id = await gw.insert('categories', uid, {'name': 'Food'});

      final docs = await store.allDocs('categories', uid);
      expect(docs.single['id'], id);
      expect(docs.single['name'], 'Food');

      final ops = await store.pendingOps();
      expect(ops.single.kind, OpKind.insert);
      expect(ops.single.id, id);
      expectClientUntouched();
    });

    test('insertMany queues one op per row', () async {
      final gw = OfflineGateway(client, store, online: false);
      await gw.insertMany('transactions', uid, [
        {'id': 't1', 'amount': 1},
        {'id': 't2', 'amount': 2},
      ]);
      final ops = await store.pendingOps();
      expect(ops.map((o) => o.id), ['t1', 't2']);
      expect(ops.every((o) => o.kind == OpKind.insert), isTrue);
      expect((await store.allDocs('transactions', uid)).length, 2);
    });

    test('update merges into the mirror and queues an update op', () async {
      await store.putRecord('categories', 'c1', uid,
          {'id': 'c1', 'name': 'Old', 'color': 1});
      final gw = OfflineGateway(client, store, online: false);
      await gw.update('categories', uid, 'c1', {'name': 'New'});

      final doc = await store.doc('categories', 'c1');
      expect(doc!['name'], 'New');
      expect(doc['color'], 1); // untouched field preserved
      final ops = await store.pendingOps();
      expect(ops.single.kind, OpKind.update);
      expect(ops.single.payload, {'name': 'New'});
    });

    test('delete of an unsynced insert cancels the op (no delete queued)',
        () async {
      final gw = OfflineGateway(client, store, online: false);
      final id = await gw.insert('categories', uid, {'name': 'Temp'});
      await gw.delete('categories', id);

      expect(await store.pendingCount(), 0);
      expect(await store.allDocs('categories', uid), isEmpty);
      expectClientUntouched();
    });

    test('delete of a synced row tombstones it and queues a delete op',
        () async {
      await store.putRecord('categories', 'srv1', uid, {'id': 'srv1'});
      final gw = OfflineGateway(client, store, online: false);
      await gw.delete('categories', 'srv1');

      expect(await store.allDocs('categories', uid), isEmpty);
      final ops = await store.pendingOps();
      expect(ops.single.kind, OpKind.delete);
      expect(ops.single.id, 'srv1');
    });

    test('deleteBy expands a group into one delete op per member', () async {
      await store.putRecord('transactions', 't1', uid,
          {'id': 't1', 'installment_group': 'g1'});
      await store.putRecord('transactions', 't2', uid,
          {'id': 't2', 'installment_group': 'g1'});
      final gw = OfflineGateway(client, store, online: false);
      await gw.deleteBy('transactions', uid, 'installment_group', 'g1');

      final ops = await store.pendingOps();
      expect(ops.map((o) => o.id).toSet(), {'t1', 't2'});
      expect(ops.every((o) => o.kind == OpKind.delete), isTrue);
      expect(await store.allDocs('transactions', uid), isEmpty);
    });
  });

  group('onQueued callback', () {
    test('fires when an offline write is queued', () async {
      var calls = 0;
      final gw = OfflineGateway(client, store,
          online: false, onQueued: () => calls++);
      await gw.insert('categories', uid, {'name': 'A'});
      expect(calls, 1);
    });

    test('fires when a pending insert is cancelled by a delete', () async {
      var calls = 0;
      final gw = OfflineGateway(client, store,
          online: false, onQueued: () => calls++);
      final id = await gw.insert('categories', uid, {'name': 'A'}); // +1
      await gw.delete('categories', id); // cancels the queued insert → +1
      expect(calls, 2);
      expect(await store.pendingCount(), 0);
    });
  });

  group('pass-through without a store (web/tests)', () {
    test('gateway reports it is not offline-capable', () {
      final gw = OfflineGateway(client, null, online: true);
      expect(gw.isOfflineCapable, isFalse);
    });
  });

  group('online writes and reads with a non-empty queue', () {
    test('an update to a row whose insert is still queued goes behind it', () async {
      final id = await OfflineGateway(client, store, online: false).insert('categories', uid, {'name': 'Food'});

      await OfflineGateway(client, store, online: true).update('categories', uid, id, {'name': 'Groceries'});

      // Sent now it would match 0 rows, and the queued insert would replay the
      // old name afterwards.
      expectClientUntouched();
      final ops = await store.pendingOps();
      expect(ops.map((o) => o.kind), [OpKind.insert, OpKind.update]);
    });

    test('a row with a queued op keeps its local version over the server copy', () async {
      await store.putRecord('categories', 'c1', uid, {'id': 'c1', 'name': 'Old'});
      await OfflineGateway(client, store, online: false).update('categories', uid, 'c1', {'name': 'Edited'});

      final result = await OfflineGateway(client, store, online: true).readList<Map<String, dynamic>>(
        entity: 'categories',
        userId: uid,
        remote: () async => [
          {'id': 'c1', 'name': 'Old'},
          {'id': 'c2', 'name': 'B'},
        ],
        cached: () => store.allDocs('categories', uid),
        fromMap: _identity,
        idOf: _idOf,
      );

      expect({for (final r in result) r['id']: r['name']}, {'c1': 'Edited', 'c2': 'B'});
    });
  });
}
