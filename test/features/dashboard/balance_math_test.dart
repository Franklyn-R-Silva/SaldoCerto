// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/dashboard/presentation/dashboard_providers.dart';

void main() {
  test('remaining = income - fixed bills - variable expenses', () {
    final container = ProviderContainer(overrides: [
      totalIncomeProvider.overrideWithValue(3000),
      fixedBillsProvider.overrideWithValue(1200),
      totalSpentProvider.overrideWithValue(500),
    ]);
    addTearDown(container.dispose);

    expect(container.read(remainingProvider), 1300);
  });

  test('unbudgeted = salary - total budgeted (negative when over-allocated)',
      () {
    final container = ProviderContainer(overrides: [
      salaryProvider.overrideWithValue(3000),
      totalBudgetedProvider.overrideWithValue(3200),
    ]);
    addTearDown(container.dispose);

    expect(container.read(unbudgetedProvider), -200);
  });
}
