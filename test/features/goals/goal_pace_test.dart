// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/goals/domain/goal_pace.dart';
import 'package:saldocerto/features/goals/domain/models/savings_goal.dart';

void main() {
  group('monthsUntil', () {
    test('counts calendar months ahead', () {
      expect(monthsUntil(DateTime(2026, 12, 1), DateTime(2026, 7, 15)), 5);
      expect(monthsUntil(DateTime(2027, 1, 1), DateTime(2026, 7, 1)), 6);
    });

    test('same month or past → floored at 1', () {
      expect(monthsUntil(DateTime(2026, 7, 20), DateTime(2026, 7, 1)), 1);
      expect(monthsUntil(DateTime(2026, 1, 1), DateTime(2026, 7, 1)), 1);
    });
  });

  group('suggestedMonthlyDeposit', () {
    test('remaining split across months', () {
      final v = suggestedMonthlyDeposit(
          remaining: 1000, target: DateTime(2026, 12, 1), now: DateTime(2026, 7, 1));
      expect(v, closeTo(200, 1e-9)); // 1000 / 5
    });

    test('nothing left → 0', () {
      final v = suggestedMonthlyDeposit(
          remaining: 0, target: DateTime(2026, 12, 1), now: DateTime(2026, 7, 1));
      expect(v, 0);
    });

    test('past deadline → full remaining this month', () {
      final v = suggestedMonthlyDeposit(
          remaining: 300, target: DateTime(2026, 1, 1), now: DateTime(2026, 7, 1));
      expect(v, 300);
    });
  });

  group('SavingsGoal targetDate serialization', () {
    test('round-trips through fromMap/toInsert and copyWith can clear it', () {
      final g = SavingsGoal.fromMap({
        'id': 'g',
        'name': 'Viagem',
        'target_amount': 5000,
        'saved_amount': 1000,
        'target_date': '2026-12-31',
      });
      expect(g.targetDate, DateTime(2026, 12, 31));
      expect(g.toInsert('u')['target_date'], '2026-12-31');

      // copyWith without the arg keeps the date; passing null clears it.
      expect(g.copyWith(name: 'Nova').targetDate, DateTime(2026, 12, 31));
      expect(g.copyWith(targetDate: null).targetDate, isNull);
      expect(g.copyWith(targetDate: null).toUpdate()['target_date'], isNull);
    });

    test('absent target_date → null', () {
      final g = SavingsGoal.fromMap({
        'id': 'g',
        'name': 'X',
        'target_amount': 100,
        'saved_amount': 0,
      });
      expect(g.targetDate, isNull);
    });
  });
}
