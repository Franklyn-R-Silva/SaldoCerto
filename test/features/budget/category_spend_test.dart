// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';

Category _cat(double limit) => Category(
      id: '1',
      name: 'Mercado',
      colorValue: 0xFF1E8E5A,
      iconKey: 'food',
      monthlyLimit: limit,
    );

void main() {
  group('CategorySpend', () {
    test('under budget: remaining and progress computed', () {
      final s = CategorySpend(category: _cat(100), spent: 40);
      expect(s.remaining, 60);
      expect(s.progress, 0.4);
      expect(s.overBudget, isFalse);
    });

    test('over budget: progress clamps to 1 and flag is set', () {
      final s = CategorySpend(category: _cat(100), spent: 120);
      expect(s.overBudget, isTrue);
      expect(s.remaining, -20);
      expect(s.progress, 1.0);
    });

    test('no limit: progress is 0 and never over budget', () {
      final s = CategorySpend(category: _cat(0), spent: 500);
      expect(s.progress, 0);
      expect(s.overBudget, isFalse);
    });

    test('rollover expands the effective budget', () {
      // Limit 200 + 80 rolled over = 280 available; spent 250.
      final s = CategorySpend(category: _cat(200), spent: 250, rollover: 80);
      expect(s.available, 280);
      expect(s.remaining, 30);
      expect(s.overBudget, isFalse);
      expect(s.progress, closeTo(250 / 280, 1e-9));
    });

    test('rollover: over budget only past limit + rollover', () {
      final s = CategorySpend(category: _cat(200), spent: 300, rollover: 80);
      expect(s.available, 280);
      expect(s.overBudget, isTrue);
      expect(s.remaining, -20);
      expect(s.progress, 1.0);
    });

    test('rollover defaults to 0 (behaviour unchanged)', () {
      final s = CategorySpend(category: _cat(100), spent: 40);
      expect(s.rollover, 0);
      expect(s.available, 100);
      expect(s.remaining, 60);
    });
  });
}
