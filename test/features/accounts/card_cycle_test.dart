// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/accounts/application/accounts_providers.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';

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

  group('cardStatusNow (closing 10, due 17)', () {
    final card = _card(closing: 10, due: 17);

    test('before closing → open, counts down to closing', () {
      final s = cardStatusNow(card, DateTime(2026, 7, 5))!;
      expect(s.status, CardStatus.open);
      expect(s.closingDate, DateTime(2026, 7, 10));
      expect(s.dueDate, DateTime(2026, 7, 17));
      expect(s.daysToClose, 5);
    });

    test('on the closing day → still open (closes today)', () {
      final s = cardStatusNow(card, DateTime(2026, 7, 10))!;
      expect(s.status, CardStatus.open);
      expect(s.daysToClose, 0);
    });

    test('between closing and due → closed, counts down to due', () {
      final s = cardStatusNow(card, DateTime(2026, 7, 12))!;
      expect(s.status, CardStatus.closed);
      expect(s.dueDate, DateTime(2026, 7, 17));
      expect(s.daysToDue, 5);
      expect(s.closingDate, DateTime(2026, 8, 10)); // next invoice's closing
    });

    test('on the due day → still closed (due today)', () {
      final s = cardStatusNow(card, DateTime(2026, 7, 17))!;
      expect(s.status, CardStatus.closed);
      expect(s.daysToDue, 0);
    });

    test('after the due date → next invoice is the open one', () {
      final s = cardStatusNow(card, DateTime(2026, 7, 20))!;
      expect(s.status, CardStatus.open);
      expect(s.closingDate, DateTime(2026, 8, 10));
      expect(s.daysToClose, 21);
    });
  });

  group('cardStatusNow (closing 25, due 5 → due rolls to next month)', () {
    final card = _card(closing: 25, due: 5);

    test('before closing → open, due is next month', () {
      final s = cardStatusNow(card, DateTime(2026, 7, 20))!;
      expect(s.status, CardStatus.open);
      expect(s.daysToClose, 5);
      expect(s.dueDate, DateTime(2026, 8, 5));
    });

    test('after closing, before the rolled due → closed', () {
      final s = cardStatusNow(card, DateTime(2026, 7, 26))!;
      expect(s.status, CardStatus.closed);
      expect(s.dueDate, DateTime(2026, 8, 5));
      expect(s.daysToDue, 10);
    });

    test('into the next month, still owing the invoice that closed on the 25th',
        () {
      // Regression: on 08/03 the statement closed on 07/25 is due on 08/05 (2 days),
      // while August's is still accumulating. Looking only at the current month's cycle
      // reported "open, due 09/05" and the payment disappeared from the screen.
      final s = cardStatusNow(card, DateTime(2026, 8, 3))!;
      expect(s.status, CardStatus.closed);
      expect(s.dueDate, DateTime(2026, 8, 5));
      expect(s.daysToDue, 2);
      expect(s.closingDate, DateTime(2026, 8, 25)); // the statement open right now
      expect(s.daysToClose, 22);
    });

    test('on the rolled due day → still closed (due today)', () {
      final s = cardStatusNow(card, DateTime(2026, 8, 5))!;
      expect(s.status, CardStatus.closed);
      expect(s.dueDate, DateTime(2026, 8, 5));
      expect(s.daysToDue, 0);
    });

    test('the day after the rolled due → the open invoice takes over', () {
      final s = cardStatusNow(card, DateTime(2026, 8, 6))!;
      expect(s.status, CardStatus.open);
      expect(s.closingDate, DateTime(2026, 8, 25));
      expect(s.dueDate, DateTime(2026, 9, 5));
    });
  });

  test('cardStatusNow is null without closing/due day', () {
    expect(cardStatusNow(_card(closing: 10), DateTime(2026, 7, 5)), isNull);
    expect(cardStatusNow(_card(), DateTime(2026, 7, 5)), isNull);
  });
}
