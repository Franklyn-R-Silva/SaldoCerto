// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';

Category _cat(CategoryBucket? bucket) => Category(
      id: 'c',
      name: 'X',
      colorValue: 0,
      iconKey: 'x',
      monthlyLimit: 0,
      bucket: bucket,
    );

void main() {
  test('bucketSummaryProvider aggregates spend by bucket, excludes unclassified',
      () {
    final c = ProviderContainer(overrides: [
      // 50/30/20 targets are a share of the recurring income base (salary +
      // recurring income), NOT one-off logged income.
      budgetBaseIncomeProvider.overrideWithValue(1000),
      savingsInflowProvider.overrideWithValue(0),
      categorySpendProvider.overrideWithValue([
        CategorySpend(category: _cat(CategoryBucket.needs), spent: 300),
        CategorySpend(category: _cat(CategoryBucket.needs), spent: 100),
        CategorySpend(category: _cat(CategoryBucket.wants), spent: 200),
        CategorySpend(category: _cat(null), spent: 999), // no bucket → excluded
      ]),
    ]);
    addTearDown(c.dispose);

    final s = c.read(bucketSummaryProvider);
    // Always needs / wants / savings, in that order.
    expect(s.map((b) => b.spent).toList(), [400, 200, 0]);
    expect(s.map((b) => b.target).toList(), [500, 300, 200]);
    expect(s[1].over, isFalse); // wants 200/300
  });

  test('transfers into savings accounts credit the savings bucket', () {
    final c = ProviderContainer(overrides: [
      budgetBaseIncomeProvider.overrideWithValue(1000),
      // A R$150 net deposit moved into a savings wallet this month.
      savingsInflowProvider.overrideWithValue(150),
      categorySpendProvider.overrideWithValue([
        CategorySpend(category: _cat(CategoryBucket.savings), spent: 50),
      ]),
    ]);
    addTearDown(c.dispose);

    final s = c.read(bucketSummaryProvider);
    // Savings = logged savings-category expense (50) + transfer inflow (150).
    expect(s[2].bucket, CategoryBucket.savings);
    expect(s[2].spent, 200); // 50 + 150
    expect(s[2].target, 200); // 20% of 1000
  });
}
