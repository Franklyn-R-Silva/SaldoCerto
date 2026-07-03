// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/dashboard/presentation/dashboard_providers.dart';
import 'package:saldocerto/features/transactions/domain/transaction.dart';
import 'package:saldocerto/features/transactions/presentation/transactions_controller.dart';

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
  DateTime? on,
}) {
  final d = on ?? DateTime(2026, 7, 15);
  return Tx.fromMap({
    'id': 't${amount * 100}$type${transferGroup ?? ''}',
    'amount': amount,
    'type': type,
    'category_id': categoryId,
    'transfer_group': transferGroup,
    'occurred_on':
        '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
  });
}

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
    test('todaySpentProvider ignores transfer legs dated today', () async {
      final now = DateTime.now();
      final c = await _container([
        _tx(amount: 25, on: now),
        _tx(amount: 500, transferGroup: 'g1', on: now),
      ]);
      expect(c.read(todaySpentProvider), 25);
    });

    test('weekSpentProvider ignores transfer legs in the current week',
        () async {
      final now = DateTime.now();
      final c = await _container([
        _tx(amount: 60, on: now),
        _tx(amount: 500, transferGroup: 'g1', on: now),
      ]);
      expect(c.read(weekSpentProvider), 60);
    });
  });

  test('empty list yields zero everywhere', () async {
    final c = await _container([]);
    expect(c.read(totalSpentProvider), 0);
    expect(c.read(extraIncomeProvider), 0);
    expect(c.read(spentByCategoryProvider), isEmpty);
  });
}
