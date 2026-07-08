// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/home/presentation/getting_started_provider.dart';

void main() {
  GettingStartedState state({
    bool tx = false,
    bool budget = false,
    bool recurring = false,
    bool goal = false,
  }) =>
      GettingStartedState(
        hasTransaction: tx,
        hasBudget: budget,
        hasRecurring: recurring,
        hasGoal: goal,
      );

  test('done counts only the completed steps', () {
    expect(state().done, 0);
    expect(state(tx: true).done, 1);
    expect(state(tx: true, budget: true).done, 2);
    expect(state(tx: true, budget: true, recurring: true, goal: true).done, 4);
  });

  test('allDone is true only when every step is complete', () {
    expect(state().allDone, isFalse);
    expect(state(tx: true, budget: true, recurring: true).allDone, isFalse);
    expect(
      state(tx: true, budget: true, recurring: true, goal: true).allDone,
      isTrue,
    );
  });

  test('total matches the number of steps', () {
    expect(GettingStartedState.total, 4);
  });
}
