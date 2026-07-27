// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/data/category_repository.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

class _MockTxRepo extends Mock implements TransactionRepository {}

class _MockCategoryRepo extends Mock implements CategoryRepository {}

/// A controllable stand-in for the signed-in user id (Riverpod 3 has no
/// StateProvider), used to simulate logging out and into another account.
class _UserId extends Notifier<String?> {
  @override
  String? build() => 'user-a';
  void set(String? value) => state = value;
}

final _userIdProvider = NotifierProvider<_UserId, String?>(_UserId.new);

/// Regression tests for the "chart keeps stale/empty data after logout + login"
/// bug: the data controllers must refetch when the signed-in account changes,
/// otherwise they serve the previous session's cached rows (the local mirror is
/// wiped on sign-out, so that means stale data — or nothing).
void main() {
  setUpAll(() {
    registerFallbackValue(MonthRange(DateTime(2020)));
  });

  test('transactions refetch when the signed-in user id changes', () async {
    final repo = _MockTxRepo();
    final forUserA = <Tx>[]; // distinct list instances so we can assert identity
    final forUserB = <Tx>[];
    var call = 0;
    when(() => repo.fetchForMonth(any()))
        .thenAnswer((_) async => (++call) == 1 ? forUserA : forUserB);

    
    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWith((ref) => ref.watch(_userIdProvider)),
    ]);
    addTearDown(c.dispose);
    // Keep the provider subscribed so it rebuilds on dependency changes.
    c.listen(transactionsControllerProvider, (_, _) {});

    // First account's data.
    expect(await c.read(transactionsControllerProvider.future), same(forUserA));

    // Simulate signing out + signing into a different account.
    c.read(_userIdProvider.notifier).set('user-b');

    // It must refetch — not keep the first account's cached list.
    expect(await c.read(transactionsControllerProvider.future), same(forUserB));
    verify(() => repo.fetchForMonth(any())).called(2);
  });

  test('transactions do NOT refetch on an unrelated rebuild (same user id)',
      () async {
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);

    
    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWith((ref) => ref.watch(_userIdProvider)),
    ]);
    addTearDown(c.dispose);
    c.listen(transactionsControllerProvider, (_, _) {});
    await c.read(transactionsControllerProvider.future);

    // Re-setting the same id must not trigger a refetch (token refresh case).
    c.read(_userIdProvider.notifier).set('user-a');
    await c.read(transactionsControllerProvider.future);

    verify(() => repo.fetchForMonth(any())).called(1);
  });

  test('categories refetch when the signed-in user id changes', () async {
    final repo = _MockCategoryRepo();
    final forUserA = <Category>[];
    final forUserB = <Category>[];
    var call = 0;
    when(() => repo.fetchAll())
        .thenAnswer((_) async => (++call) == 1 ? forUserA : forUserB);

    
    final c = ProviderContainer(overrides: [
      categoryRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWith((ref) => ref.watch(_userIdProvider)),
    ]);
    addTearDown(c.dispose);
    c.listen(categoriesControllerProvider, (_, _) {});

    expect(await c.read(categoriesControllerProvider.future), same(forUserA));

    c.read(_userIdProvider.notifier).set('user-b');

    expect(await c.read(categoriesControllerProvider.future), same(forUserB));
    verify(() => repo.fetchAll()).called(2);
  });
}
