// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/budget/domain/category.dart';
import 'package:saldocerto/features/dashboard/presentation/dashboard_providers.dart';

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
  });
}
