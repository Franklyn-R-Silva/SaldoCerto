// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/domain/models/budget_method.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';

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

  group('suggestCategoryLimits', () {
    Category cat(String id, double limit, {CategoryBucket? bucket}) => Category(
          id: id,
          name: id,
          colorValue: 0,
          iconKey: 'x',
          monthlyLimit: limit,
          bucket: bucket,
        );

    test('no salary or no categories → nothing', () {
      expect(
          suggestCategoryLimits(
              salary: 0, uses503020: false, categories: [cat('a', 0)]),
          isEmpty);
      expect(
          suggestCategoryLimits(
              salary: 1000, uses503020: false, categories: const []),
          isEmpty);
    });

    test('without method: splits the unbudgeted salary evenly over empty ones',
        () {
      final s = suggestCategoryLimits(
        salary: 1000,
        uses503020: false,
        categories: [cat('a', 0), cat('b', 0), cat('c', 400)],
      );
      // 400 already set → 600 left over 2 empty = 300 each; 'c' untouched.
      expect(s, {'a': 300.0, 'b': 300.0});
      expect(s.containsKey('c'), isFalse);
    });

    test('with 50/30/20: needs/wants get bucket share, savings is skipped', () {
      final s = suggestCategoryLimits(
        salary: 1000,
        uses503020: true,
        categories: [
          cat('n1', 0, bucket: CategoryBucket.needs),
          cat('n2', 0, bucket: CategoryBucket.needs),
          cat('w1', 0, bucket: CategoryBucket.wants),
          cat('s1', 0, bucket: CategoryBucket.savings),
        ],
      );
      expect(s['n1'], 250.0); // 50% of 1000 = 500 over 2 needs
      expect(s['n2'], 250.0);
      expect(s['w1'], 300.0); // 30% of 1000 over 1 want
      expect(s.containsKey('s1'), isFalse); // savings never capped
    });

    test('a null bucket falls back to needs when the method is on', () {
      final s = suggestCategoryLimits(
        salary: 1000,
        uses503020: true,
        categories: [cat('x', 0)], // no bucket
      );
      expect(s['x'], 500.0); // whole 50% needs share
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
