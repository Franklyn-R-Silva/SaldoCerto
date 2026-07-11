// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/offline_gateway.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';

class _MockClient extends Mock implements SupabaseClient {}

class _MockAuth extends Mock implements GoTrueClient {}

class _MockUser extends Mock implements User {}

/// Regression tests for the transfer flow (transfer_group), which had no
/// coverage. A transfer is stored as TWO linked legs — an expense on the source
/// account and an income on the destination — sharing one `transfer_group` so
/// they are created and deleted as a pair. The gateway is exercised in offline
/// mode so the two legs land in the in-memory mirror without any network.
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

  test('addTransfer creates two legs sharing one transfer_group', () async {
    await repo().addTransfer(
      amount: 150,
      occurredOn: DateTime(2026, 7, 10),
      sourceAccountId: 'acc-source',
      destAccountId: 'acc-dest',
      sourceDescription: 'Transferência enviada',
      destDescription: 'Transferência recebida',
    );

    final docs = await store.allDocs(kEntityTransactions, uid);
    expect(docs.length, 2, reason: 'a transfer is exactly two legs');

    // Both legs are linked by the same non-null transfer_group.
    final groups = docs.map((d) => d['transfer_group']).toSet();
    expect(groups.length, 1);
    expect(groups.single, isNotNull);

    // Source leg is an expense on the source account; dest leg an income on dest.
    final expense = docs.firstWhere((d) => d['type'] == 'expense');
    final income = docs.firstWhere((d) => d['type'] == 'income');
    expect(expense['account_id'], 'acc-source');
    expect(income['account_id'], 'acc-dest');
    expect((expense['amount'] as num).toDouble(), 150.0);
    expect((income['amount'] as num).toDouble(), 150.0);
    expect(expense['description'], 'Transferência enviada');
    expect(income['description'], 'Transferência recebida');
  });

  test('deleteTransferGroup removes both legs of the pair', () async {
    final r = repo();
    await r.addTransfer(
      amount: 50,
      occurredOn: DateTime(2026, 7, 1),
      sourceAccountId: 'a',
      destAccountId: 'b',
      sourceDescription: 'saiu',
      destDescription: 'entrou',
    );
    final group =
        (await store.allDocs(kEntityTransactions, uid)).first['transfer_group']
            as String;

    await r.deleteTransferGroup(group);

    expect(await store.allDocs(kEntityTransactions, uid), isEmpty,
        reason: 'deleting the group must remove both legs together');
  });

  test('deleting one transfer group leaves an unrelated transfer intact',
      () async {
    final r = repo();
    await r.addTransfer(
      amount: 10,
      occurredOn: DateTime(2026, 7, 1),
      sourceAccountId: 'a',
      destAccountId: 'b',
      sourceDescription: 'g1 saiu',
      destDescription: 'g1 entrou',
    );
    final firstGroup =
        (await store.allDocs(kEntityTransactions, uid)).first['transfer_group']
            as String;

    await r.addTransfer(
      amount: 20,
      occurredOn: DateTime(2026, 7, 2),
      sourceAccountId: 'a',
      destAccountId: 'b',
      sourceDescription: 'g2 saiu',
      destDescription: 'g2 entrou',
    );

    await r.deleteTransferGroup(firstGroup);

    final remaining = await store.allDocs(kEntityTransactions, uid);
    expect(remaining.length, 2, reason: 'only the first transfer was deleted');
    expect(remaining.every((d) => d['transfer_group'] != firstGroup), isTrue);
  });
}
