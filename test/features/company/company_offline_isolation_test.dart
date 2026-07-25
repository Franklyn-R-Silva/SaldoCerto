// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

// Project imports:
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/outbox_op.dart';

/// Fresh in-memory store per test (ffi backend, no plugin).
Future<LocalStore> _open() =>
    LocalStore.open(factory: databaseFactoryFfi, path: inMemoryDatabasePath);

void main() {
  setUpAll(sqfliteFfiInit);

  group('company offline entity config', () {
    test('company tables are registered and company-scoped', () {
      final byTable = {for (final e in kOfflineEntities) e.table: e};
      for (final t in const [
        'companies',
        'company_categories',
        'company_transactions',
      ]) {
        expect(byTable[t], isNotNull, reason: '$t must be mirrored');
        expect(byTable[t]!.companyScoped, isTrue,
            reason: '$t must be company-scoped (RLS, no user column)');
      }
      // User-owned tables stay user-scoped.
      expect(byTable['transactions']!.companyScoped, isFalse);
    });
  });

  group('company mirror isolation', () {
    const uid = 'user-A';

    test('company A and B rows coexist but read filters keep them apart',
        () async {
      final store = await _open();
      await store.putRecord('company_transactions', 't1', uid,
          {'id': 't1', 'company_id': 'A', 'amount': 10});
      await store.putRecord('company_transactions', 't2', uid,
          {'id': 't2', 'company_id': 'B', 'amount': 20});

      final all = await store.allDocs('company_transactions', uid);
      expect(all.length, 2);

      // The repository read path filters by company_id — simulate it here.
      final companyA =
          all.where((d) => d['company_id'] == 'A').map((d) => d['id']).toList();
      final companyB =
          all.where((d) => d['company_id'] == 'B').map((d) => d['id']).toList();
      expect(companyA, ['t1']);
      expect(companyB, ['t2']);
      await store.close();
    });

    test('company rows are invisible to a different account on the device',
        () async {
      final store = await _open();
      await store.putRecord('company_transactions', 't1', uid,
          {'id': 't1', 'company_id': 'A', 'amount': 10});
      // Another account signs in on the same device.
      final other = await store.allDocs('company_transactions', 'user-B');
      expect(other, isEmpty);
      await store.close();
    });

    test('wipe clears company rows (sign-out never bleeds accounts)', () async {
      final store = await _open();
      await store.putRecord('company_transactions', 't1', uid,
          {'id': 't1', 'company_id': 'A'});
      await store.wipe();
      expect(await store.allDocs('company_transactions', uid), isEmpty);
      await store.close();
    });
  });

  group('company outbox replay targeting', () {
    test('a queued company insert keeps its table for replay', () async {
      final store = await _open();
      await store.enqueue('company_transactions', OpKind.insert, 't1',
          {'id': 't1', 'company_id': 'A', 'amount': 5});
      final ops = await store.pendingOps();
      expect(ops.single.entity, 'company_transactions');
      expect(ops.single.kind, OpKind.insert);
      expect(ops.single.payload?['company_id'], 'A');
      await store.close();
    });
  });
}
