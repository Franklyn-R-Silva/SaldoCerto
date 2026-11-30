// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// Fake transactions controller returning a fixed list (no repository).
class _FakeTxController extends TransactionsController {
  _FakeTxController(this.data);
  final List<Tx> data;
  @override
  Future<List<Tx>> build() async => data;
}

Tx _tx({
  required double amount,
  String type = 'expense',
  String? categoryId,
  String? transferGroup,
  String? accountId,
  DateTime? on,
}) {
  final d = on ?? DateTime(2026, 7, 15);
  return Tx.fromMap({
    'id': 't${amount * 100}$type${transferGroup ?? ''}${accountId ?? ''}',
    'amount': amount,
    'type': type,
    'category_id': categoryId,
    'transfer_group': transferGroup,
    'account_id': accountId,
    'occurred_on':
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
  });
}

Account _savingsAccount(String id) => Account(
      id: id,
      name: 'Poupança',
      type: AccountType.savings,
      colorValue: 0,
    );

Future<ProviderContainer> _container(List<Tx> txs) async {
  final c = ProviderContainer(overrides: [
    transactionsControllerProvider.overrideWith(() => _FakeTxController(txs)),
  ]);
  addTearDown(c.dispose);
  await c.read(transactionsControllerProvider.future);
  return c;
}

void main() {
  group('totalSpentProvider', () {
    test('sums expenses and ignores income', () async {
      final c = await _container([
        _tx(amount: 100),
        _tx(amount: 40),
        _tx(amount: 999, type: 'income'),
      ]);
      expect(c.read(totalSpentProvider), 140);
    });

    test('excludes transfer legs (money moved between wallets is not spending)',
        () async {
      final c = await _container([
        _tx(amount: 100),
        _tx(amount: 500, transferGroup: 'g1'), // transfer expense leg
      ]);
      expect(c.read(totalSpentProvider), 100);
    });
  });

  group('extraIncomeProvider', () {
    test('sums income and excludes transfer legs', () async {
      final c = await _container([
        _tx(amount: 200, type: 'income'),
        _tx(amount: 500, type: 'income', transferGroup: 'g1'), // transfer dest
      ]);
      expect(c.read(extraIncomeProvider), 200);
    });
  });

  group('spentByCategoryProvider', () {
    test('aggregates by category, null key for uncategorized, no transfers',
        () async {
      final c = await _container([
        _tx(amount: 30, categoryId: 'food'),
        _tx(amount: 20, categoryId: 'food'),
        _tx(amount: 10), // uncategorized
        _tx(amount: 500, transferGroup: 'g1'), // excluded
      ]);
      final map = c.read(spentByCategoryProvider);
      expect(map['food'], 50);
      expect(map[null], 10);
      expect(map.values.fold<double>(0, (s, v) => s + v), 60);
    });
  });

  group('today / week spending exclude transfers', () {
    // today/week fetch the week window by purchase date; override that provider
    // directly (the transfer/expense filtering still runs in today/weekSpent).
    Future<ProviderContainer> weekContainer(List<Tx> txs) async {
      final c = ProviderContainer(overrides: [
        currentWeekTxProvider.overrideWith((ref) async => txs),
      ]);
      addTearDown(c.dispose);
      await c.read(currentWeekTxProvider.future);
      return c;
    }

    test('todaySpentProvider ignores transfer legs dated today', () async {
      final now = DateTime.now();
      final c = await weekContainer([
        _tx(amount: 25, on: now),
        _tx(amount: 500, transferGroup: 'g1', on: now),
      ]);
      expect(c.read(todaySpentProvider), 25);
    });

    test('weekSpentProvider ignores transfer legs in the current week',
        () async {
      final now = DateTime.now();
      final c = await weekContainer([
        _tx(amount: 60, on: now),
        _tx(amount: 500, transferGroup: 'g1', on: now),
      ]);
      expect(c.read(weekSpentProvider), 60);
    });
  });

  group('savingsInflowProvider', () {
    Future<ProviderContainer> savingsContainer(List<Tx> txs) async {
      final c = ProviderContainer(overrides: [
        transactionsControllerProvider.overrideWith(() => _FakeTxController(txs)),
        accountLookupProvider.overrideWithValue({'sav': _savingsAccount('sav')}),
      ]);
      addTearDown(c.dispose);
      await c.read(transactionsControllerProvider.future);
      return c;
    }

    test('nets deposits minus withdrawals on savings accounts', () async {
      final c = await savingsContainer([
        // Deposit into savings (income leg of a transfer).
        _tx(amount: 300, type: 'income', transferGroup: 'g1', accountId: 'sav'),
        // Withdrawal from savings (expense leg of a transfer).
        _tx(amount: 100, transferGroup: 'g2', accountId: 'sav'),
        // A plain expense on the savings account is not a transfer → ignored.
        _tx(amount: 999, accountId: 'sav'),
        // A transfer on a non-savings account → ignored (unknown id).
        _tx(amount: 500, type: 'income', transferGroup: 'g3', accountId: 'chk'),
      ]);
      expect(c.read(savingsInflowProvider), 200); // 300 − 100
    });

    test('floors at zero when withdrawals exceed deposits', () async {
      final c = await savingsContainer([
        _tx(amount: 50, type: 'income', transferGroup: 'g1', accountId: 'sav'),
        _tx(amount: 200, transferGroup: 'g2', accountId: 'sav'),
      ]);
      expect(c.read(savingsInflowProvider), 0);
    });
  });

  test('empty list yields zero everywhere', () async {
    final c = await _container([]);
    expect(c.read(totalSpentProvider), 0);
    expect(c.read(extraIncomeProvider), 0);
    expect(c.read(spentByCategoryProvider), isEmpty);
  });

  group('safeToSpendTodayProvider', () {
    test("subtracts today's expenses once, not twice", () async {
      final now = DateTime.now();
      final c = ProviderContainer(overrides: [
        transactionsControllerProvider.overrideWith(() => _FakeTxController([_tx(amount: 400, on: now)])),
        isCurrentMonthProvider.overrideWithValue(true),
        totalIncomeProvider.overrideWithValue(3000),
        // The month's balance AFTER today's 400 was already taken out.
        remainingProvider.overrideWithValue(600),
        todaySpentProvider.overrideWithValue(400),
      ]);
      addTearDown(c.dispose);
      await c.read(transactionsControllerProvider.future);

      final daysLeft = DateTime(now.year, now.month + 1, 0).day - now.day + 1;
      final safe = c.read(safeToSpendTodayProvider);
      // Spread from the start-of-day balance (600 + 400), then today's 400 once.
      expect(safe?.perDay, closeTo(1000 / daysLeft, 0.001));
      final left = 1000 / daysLeft - 400;
      expect(safe?.remainingToday, closeTo(left < 0 ? 0 : left, 0.001));
    });
  });
}
