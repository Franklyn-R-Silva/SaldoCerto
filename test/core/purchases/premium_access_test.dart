// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/purchases/premium_access.dart';

void main() {
  group('canAddCategory', () {
    test('free user is capped at the free category limit', () {
      expect(
          canAddCategory(premium: false, currentCount: kFreeCategoryLimit - 1),
          isTrue);
      expect(canAddCategory(premium: false, currentCount: kFreeCategoryLimit),
          isFalse);
    });

    test('premium user is unlimited', () {
      expect(canAddCategory(premium: true, currentCount: 999), isTrue);
    });
  });

  group('canAddGoal', () {
    test('free user may create up to the free goal limit', () {
      expect(canAddGoal(premium: false, currentCount: 0), isTrue);
      expect(canAddGoal(premium: false, currentCount: kFreeGoalLimit), isFalse);
    });

    test('premium user is unlimited', () {
      expect(canAddGoal(premium: true, currentCount: 50), isTrue);
    });
  });

  group('canViewFullHistory', () {
    test('only premium sees the full history', () {
      expect(canViewFullHistory(premium: false), isFalse);
      expect(canViewFullHistory(premium: true), isTrue);
    });
  });
}
