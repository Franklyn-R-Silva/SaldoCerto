// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/goals/domain/models/savings_goal.dart';

SavingsGoal _goal({double target = 1000, double saved = 0}) {
  return SavingsGoal(
    id: '1',
    name: 'Reserva',
    targetAmount: target,
    savedAmount: saved,
  );
}

void main() {
  group('SavingsGoal math', () {
    test('progress is saved / target, clamped to [0,1]', () {
      expect(_goal(saved: 0).progress, 0);
      expect(_goal(saved: 500).progress, 0.5);
      expect(_goal(saved: 1000).progress, 1);
      // Never exceeds 1 even when over-saved.
      expect(_goal(saved: 1500).progress, 1);
    });

    test('remaining is target − saved, never negative', () {
      expect(_goal(saved: 0).remaining, 1000);
      expect(_goal(saved: 400).remaining, 600);
      expect(_goal(saved: 1000).remaining, 0);
      expect(_goal(saved: 1500).remaining, 0);
    });

    test('achieved only when saved reaches the target', () {
      expect(_goal(saved: 999).achieved, isFalse);
      expect(_goal(saved: 1000).achieved, isTrue);
      expect(_goal(saved: 1200).achieved, isTrue);
    });

    test('zero/invalid target degrades gracefully', () {
      final g = _goal(target: 0, saved: 100);
      expect(g.progress, 0);
      expect(g.achieved, isFalse);
    });

    // Regression for the "100% do objetivo" bug: a goal at 99.5% must NOT read
    // as 100% while it is not yet achieved. The card truncates with floor(), so
    // the label and the achieved/"Faltam" state can no longer contradict.
    test('99.5% progress floors to 99% and is not achieved', () {
      final g = _goal(target: 1000, saved: 995);
      expect(g.achieved, isFalse);
      expect((g.progress * 100).floor(), 99);
      expect((g.progress * 100).round(), 100); // the old (buggy) behavior
      expect(g.remaining, 5);
    });
  });
}
