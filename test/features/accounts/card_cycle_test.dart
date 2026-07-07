// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/accounts/domain/account.dart';
import 'package:saldocerto/features/accounts/presentation/accounts_providers.dart';

Account _card({int? closing, int? due}) => Account(
      id: 'c',
      name: 'Card',
      type: AccountType.creditCard,
      colorValue: 0,
      closingDay: closing,
      dueDay: due,
    );

void main() {
  group('cardCycleFor', () {
    test('cycle runs (prevClose, thisClose], due same month when dueDay>closing',
        () {
      final c = cardCycleFor(_card(closing: 10, due: 17), DateTime(2026, 7, 1));
      expect(c.thisClose, DateTime(2026, 7, 10));
      expect(c.prevClose, DateTime(2026, 6, 10));
      expect(c.dueDate, DateTime(2026, 7, 17));
      expect(c.bestPurchaseDay, 11);
      expect(c.contains(DateTime(2026, 7, 5)), isTrue); // after 06-10, ≤ 07-10
      expect(c.contains(DateTime(2026, 6, 10)), isFalse); // boundary excluded
      expect(c.contains(DateTime(2026, 7, 11)), isFalse); // after closing
    });

    test('due date rolls to next month when dueDay <= closingDay', () {
      final c = cardCycleFor(_card(closing: 25, due: 5), DateTime(2026, 7, 1));
      expect(c.thisClose, DateTime(2026, 7, 25));
      expect(c.dueDate, DateTime(2026, 8, 5));
    });

    test('closing day clamps to short months; best day wraps to 1', () {
      final c = cardCycleFor(_card(closing: 31, due: 10), DateTime(2026, 2, 1));
      expect(c.thisClose, DateTime(2026, 2, 28));
      expect(c.bestPurchaseDay, 1);
    });

    test('no closing day → falls back to the calendar month', () {
      final c = cardCycleFor(_card(), DateTime(2026, 7, 1));
      expect(c.contains(DateTime(2026, 7, 15)), isTrue);
      expect(c.contains(DateTime(2026, 8, 1)), isFalse);
      expect(c.bestPurchaseDay, 1);
    });
  });
}
