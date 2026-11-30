// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

class _MockTxRepo extends Mock implements TransactionRepository {}

class _FakeCategories extends CategoriesController {
  _FakeCategories(this.data);
  final List<Category> data;
  @override
  Future<List<Category>> build() async => data;
}

class _NoBills extends RecurringController {
  @override
  Future<List<RecurringBill>> build() async => const [];
}

Category _cat(String id, DateTime? createdAt) => Category(
      id: id,
      name: id,
      colorValue: 0,
      iconKey: 'category',
      monthlyLimit: 800,
      rolloverEnabled: true,
      createdAt: createdAt,
    );

void main() {
  setUpAll(() => registerFallbackValue(MonthRange(DateTime(2020))));

  test('rollover only carries a leftover for categories that existed last month', () async {
    final now = DateTime.now();
    final repo = _MockTxRepo();
    when(() => repo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);

    final c = ProviderContainer(overrides: [
      transactionRepositoryProvider.overrideWithValue(repo),
      authUserIdProvider.overrideWithValue('u'),
      categoriesControllerProvider.overrideWith(
        () => _FakeCategories([
          _cat('old', DateTime(now.year, now.month - 2, 10)),
          _cat('new', DateTime(now.year, now.month, 1, 9)),
          _cat('unsynced', null),
        ]),
      ),
      recurringControllerProvider.overrideWith(_NoBills.new),
    ]);
    addTearDown(c.dispose);
    await c.read(transactionsControllerProvider.future);
    await c.read(categoriesControllerProvider.future);
    await c.read(recurringControllerProvider.future);

    final rollover = await c.read(categoryRolloverProvider.future);
    expect(rollover['old'], 800); // nothing spent last month: full limit carries
    expect(rollover['new'], 0); // created this month: there was no last month
    expect(rollover['unsynced'], 800); // unknown creation date keeps the old rule
  });

  test('Category.fromMap reads created_at', () {
    final c = Category.fromMap({
      'id': 'c',
      'name': 'Mercado',
      'created_at': '2026-11-05T12:00:00+00:00',
    });
    expect(c.createdAt?.toUtc(), DateTime.utc(2026, 11, 5, 12));
    expect(Category.fromMap({'id': 'c', 'name': 'x'}).createdAt, isNull);
  });
}
