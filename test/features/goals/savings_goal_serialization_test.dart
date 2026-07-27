// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/goals/domain/models/savings_goal.dart';

void main() {
  group('SavingsGoal.fromMap', () {
    test('defaults saved_amount to 0 when absent', () {
      final g = SavingsGoal.fromMap({
        'id': 'g1',
        'name': 'Emergency',
        'target_amount': 1000,
      });
      expect(g.savedAmount, 0);
      expect(g.targetAmount, 1000);
    });

    test('throws when target_amount is missing (non-null contract)', () {
      expect(
        () => SavingsGoal.fromMap({'id': 'g1', 'name': 'X'}),
        throwsA(anything),
      );
    });
  });

  test('toInsert/toUpdate carry the amounts', () {
    const g = SavingsGoal(
        id: 'g1', name: 'Trip', targetAmount: 3000, savedAmount: 250);
    expect(g.toInsert('u1'), {
      'user_id': 'u1',
      'name': 'Trip',
      'target_amount': 3000,
      'saved_amount': 250,
      'target_date': null,
    });
    expect(g.toUpdate()['saved_amount'], 250);
  });

  test('copyWith updates savedAmount immutably', () {
    const g =
        SavingsGoal(id: 'g1', name: 'Trip', targetAmount: 3000, savedAmount: 0);
    final after = g.copyWith(savedAmount: 500);
    expect(g.savedAmount, 0);
    expect(after.savedAmount, 500);
    expect(after.progress, closeTo(500 / 3000, 1e-9));
  });
}
