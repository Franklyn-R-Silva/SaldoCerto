// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/failure.dart';
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/offline_gateway.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';

class _MockClient extends Mock implements SupabaseClient {}

class _MockAuth extends Mock implements GoTrueClient {}

class _MockUser extends Mock implements User {}

/// Flow-level regression tests for installment plans. The static math
/// (`splitInstallmentAmounts`, `installmentDate`) is covered in
/// installments_test.dart; this file exercises the repository methods that
/// actually build and replace the rows — `addInstallments` and
/// `replaceInstallmentGroup` — over an in-memory offline mirror.
void main() {
  setUpAll(sqfliteFfiInit);

  const uid = 'user-1';
  late LocalStore store;
  late SupabaseClient client;

  setUp(() async {
    store = await LocalStore.open(
        factory: databaseFactoryFfi, path: inMemoryDatabasePath);
    client = _MockClient();
    final auth = _MockAuth();
    final user = _MockUser();
    when(() => client.auth).thenReturn(auth);
    when(() => auth.currentUser).thenReturn(user);
    when(() => user.id).thenReturn(uid);
  });

  tearDown(() => store.close());

  TransactionRepository repo() =>
      TransactionRepository(OfflineGateway(client, store, online: false), client);

  test('addInstallments creates N linked parcels, numbered, dated and summing',
      () async {
    await repo().addInstallments(
      categoryId: 'cat',
      totalAmount: 100,
      description: 'Geladeira',
      firstDate: DateTime(2026, 1, 31),
      count: 3,
      accountId: 'acc',
    );

    final docs = await store.allDocs(kEntityTransactions, uid);
    expect(docs.length, 3);

    // One shared installment_group across the three parcels.
    expect(docs.map((d) => d['installment_group']).toSet().length, 1);

    // Numbered 1..3, each marked as 3 total, all expenses.
    final byNumber = {
      for (final d in docs) d['installment_number'] as int: d,
    };
    expect(byNumber.keys.toSet(), {1, 2, 3});
    expect(docs.every((d) => d['installment_total'] == 3), isTrue);
    expect(docs.every((d) => d['type'] == 'expense'), isTrue);

    // Parcels sum back to the total (exact cents).
    final totalCents =
        docs.fold<int>(0, (s, d) => s + ((d['amount'] as num) * 100).round());
    expect(totalCents, 10000);

    // Dates advance one month, clamping the day: Jan 31 → Feb 28 → Mar 31.
    expect(byNumber[1]!['occurred_on'], '2026-01-31');
    expect(byNumber[2]!['occurred_on'], '2026-02-28');
    expect(byNumber[3]!['occurred_on'], '2026-03-31');
  });

  test('replaceInstallmentGroup swaps the plan, keeping the first-date anchor',
      () async {
    final r = repo();
    await r.addInstallments(
      categoryId: 'c',
      totalAmount: 90,
      description: 'antigo',
      firstDate: DateTime(2026, 1, 10),
      count: 3,
      accountId: 'a',
    );
    final oldGroup =
        (await store.allDocs(kEntityTransactions, uid)).first['installment_group']
            as String;

    // The anchor read hits the server first; make it fail as a network error so
    // it falls back to the cached mirror (the offline path).
    when(() => client.from(any())).thenThrow(const NetworkFailure());

    await r.replaceInstallmentGroup(
      oldGroupId: oldGroup,
      categoryId: 'c',
      totalAmount: 120,
      description: 'novo',
      count: 2,
      accountId: 'a',
    );

    final docs = await store.allDocs(kEntityTransactions, uid);
    // Old plan gone, new plan has 2 parcels.
    expect(docs.every((d) => d['installment_group'] != oldGroup), isTrue);
    expect(docs.length, 2);
    expect(docs.every((d) => d['installment_total'] == 2), isTrue);

    // Anchored at the same first date (Jan 10): parcels on Jan 10 and Feb 10.
    final dates = docs.map((d) => d['occurred_on'] as String).toList()..sort();
    expect(dates, ['2026-01-10', '2026-02-10']);

    // New total re-split: 120 / 2 = 60 each.
    final totalCents =
        docs.fold<int>(0, (s, d) => s + ((d['amount'] as num) * 100).round());
    expect(totalCents, 12000);
  });
}
