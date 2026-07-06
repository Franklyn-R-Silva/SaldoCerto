// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/domain/budget_method.dart';
import 'package:saldocerto/features/budget/domain/category.dart';

void main() {
  group('summarize503020', () {
    test('targets are 50/30/20 of income, always needs/wants/savings order', () {
      final s = summarize503020(income: 1000, spentByBucket: const {});
      expect(
        s.map((b) => b.bucket).toList(),
        [CategoryBucket.needs, CategoryBucket.wants, CategoryBucket.savings],
      );
      expect(s[0].target, 500);
      expect(s[1].target, 300);
      expect(s[2].target, 200);
      expect(s.every((b) => b.spent == 0), isTrue);
    });

    test('aggregates spend per bucket; missing buckets are zero', () {
      final s = summarize503020(income: 1000, spentByBucket: const {
        CategoryBucket.needs: 400,
        CategoryBucket.wants: 350,
      });
      expect(s[0].spent, 400); // needs
      expect(s[1].spent, 350); // wants
      expect(s[2].spent, 0); // savings — not provided
    });

    test('over flags spend above target; progress clamps to 1', () {
      final s = summarize503020(income: 1000, spentByBucket: const {
        CategoryBucket.wants: 350, // target 300
      });
      final wants = s[1];
      expect(wants.over, isTrue);
      expect(wants.progress, 1.0);
      expect(wants.remaining, -50);
    });

    test('spend under target: not over, progress fractional', () {
      final s = summarize503020(income: 1000, spentByBucket: const {
        CategoryBucket.needs: 250, // target 500
      });
      expect(s[0].over, isFalse);
      expect(s[0].progress, 0.5);
      expect(s[0].remaining, 250);
    });

    test('income 0 → targets 0, progress 0, never over', () {
      final s = summarize503020(income: 0, spentByBucket: const {
        CategoryBucket.needs: 100,
      });
      expect(s[0].target, 0);
      expect(s[0].progress, 0);
      expect(s[0].over, isFalse);
    });
  });

  group('CategoryBucket wire round-trip', () {
    test('fromWire maps known values and defaults null on unknown', () {
      expect(CategoryBucket.fromWire('needs'), CategoryBucket.needs);
      expect(CategoryBucket.fromWire('wants'), CategoryBucket.wants);
      expect(CategoryBucket.fromWire('savings'), CategoryBucket.savings);
      expect(CategoryBucket.fromWire(null), isNull);
      expect(CategoryBucket.fromWire('xyz'), isNull);
    });

    test('wire is the snake/lower name', () {
      expect(CategoryBucket.needs.wire, 'needs');
      expect(CategoryBucket.savings.wire, 'savings');
    });
  });

  group('bucketForIcon heuristic', () {
    test('discretionary icons → wants', () {
      for (final k in ['entertainment', 'shopping', 'travel']) {
        expect(bucketForIcon(k), CategoryBucket.wants, reason: k);
      }
    });

    test('savings icon → savings', () {
      expect(bucketForIcon('savings'), CategoryBucket.savings);
    });

    test('essentials and unknown default to needs', () {
      for (final k in ['home', 'food', 'transport', 'health', 'bills', 'zzz']) {
        expect(bucketForIcon(k), CategoryBucket.needs, reason: k);
      }
    });
  });
}
