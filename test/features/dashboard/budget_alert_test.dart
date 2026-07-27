// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';

Category _cat(double limit) => Category(
      id: '1',
      name: 'Lazer',
      colorValue: 0xFF1E8E5A,
      iconKey: 'fun',
      monthlyLimit: limit,
    );

void main() {
  group('budgetAlertForExpense', () {
    test('no warning when the category has no limit', () {
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(0), spent: 500),
        amount: 100,
      );
      expect(a, isNull);
    });

    test('no warning below 80%', () {
      // 40 + 20 = 60 of 100 = 60%.
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(100), spent: 40),
        amount: 20,
      );
      expect(a, isNull);
    });

    test('near-limit warning when this expense crosses 80%', () {
      // 70 + 15 = 85 of 100 = 85%.
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(100), spent: 70),
        amount: 15,
      );
      expect(a, isNotNull);
      expect(a!.level, BudgetAlertLevel.nearLimit);
      expect(a.percentUsed, 85);
      expect(a.remainingAfter, closeTo(15, 1e-9));
    });

    test('over-budget warning when crossing 100%, reporting the red amount', () {
      // 90 + 30 = 120 of 100.
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(100), spent: 90),
        amount: 30,
      );
      expect(a, isNotNull);
      expect(a!.level, BudgetAlertLevel.overBudget);
      expect(a.overBy, closeTo(20, 1e-9));
      expect(a.categoryName, 'Lazer');
    });

    test('does not nag once already past 80% (no fresh crossing)', () {
      // Already at 85%; add 5 → 90%, but 80% was crossed on an earlier add.
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(100), spent: 85),
        amount: 5,
      );
      expect(a, isNull);
    });

    test('does not nag once already over budget', () {
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(100), spent: 130),
        amount: 10,
      );
      expect(a, isNull);
    });

    test('jumping straight past 100% reports over-budget (not near-limit)', () {
      // 10 + 200 = 210 of 100: crosses both marks at once.
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(100), spent: 10),
        amount: 200,
      );
      expect(a!.level, BudgetAlertLevel.overBudget);
    });

    test('rollover expands the budget so the same spend may not warn', () {
      // limit 100 + rollover 100 = 200 available; 70 + 15 = 85 = 42.5%.
      final a = budgetAlertForExpense(
        spend: CategorySpend(category: _cat(100), spent: 70, rollover: 100),
        amount: 15,
      );
      expect(a, isNull);
    });
  });
}
