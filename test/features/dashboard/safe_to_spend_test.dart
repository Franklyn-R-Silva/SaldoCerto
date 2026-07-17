// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/dashboard/presentation/dashboard_providers.dart';

void main() {
  group('computeSafeToSpend', () {
    test('spreads the remaining balance over the days left (today included)',
        () {
      final s = computeSafeToSpend(
        remaining: 300,
        todaySpent: 0,
        daysLeftInclusive: 10,
      );
      expect(s.perDay, 30);
      expect(s.remainingToday, 30);
      expect(s.overBudget, isFalse);
    });

    test("subtracts today's spending from today's allowance", () {
      final s = computeSafeToSpend(
        remaining: 300,
        todaySpent: 12,
        daysLeftInclusive: 10,
      );
      expect(s.perDay, 30);
      expect(s.remainingToday, 18);
      expect(s.overBudget, isFalse);
    });

    test('remainingToday floors at 0 once the day allowance is used up', () {
      final s = computeSafeToSpend(
        remaining: 300,
        todaySpent: 50, // more than the 30/day allowance
        daysLeftInclusive: 10,
      );
      expect(s.perDay, 30);
      expect(s.remainingToday, 0);
      expect(s.overBudget, isFalse);
    });

    test('on the last day the full remaining balance is spendable today', () {
      final s = computeSafeToSpend(
        remaining: 250,
        todaySpent: 0,
        daysLeftInclusive: 1,
      );
      expect(s.perDay, 250);
      expect(s.remainingToday, 250);
    });

    test('daysLeftInclusive is floored at 1 (never divides by 0 or negative)',
        () {
      final s = computeSafeToSpend(
        remaining: 100,
        todaySpent: 0,
        daysLeftInclusive: 0,
      );
      expect(s.perDay, 100);
      expect(s.remainingToday, 100);
    });

    test('over budget: perDay/remainingToday are 0 and overBudget is true', () {
      final s = computeSafeToSpend(
        remaining: -40,
        todaySpent: 0,
        daysLeftInclusive: 8,
      );
      expect(s.perDay, 0);
      expect(s.remainingToday, 0);
      expect(s.overBudget, isTrue);
    });

    test('exactly zero remaining is not "over budget" but leaves nothing today',
        () {
      final s = computeSafeToSpend(
        remaining: 0,
        todaySpent: 0,
        daysLeftInclusive: 5,
      );
      expect(s.perDay, 0);
      expect(s.remainingToday, 0);
      expect(s.overBudget, isFalse);
    });
  });
}
