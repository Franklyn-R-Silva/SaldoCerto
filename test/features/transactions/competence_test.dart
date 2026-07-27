// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/transactions/domain/competence.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

void main() {
  group('competenceFor', () {
    test('no closing day (non-card) → competence equals the purchase date', () {
      final d = DateTime(2026, 7, 28);
      expect(competenceFor(d, null), d);
    });

    test('purchase after the card closed → next invoice month', () {
      // Card closes on the 25th; a purchase on the 28th lands on the invoice
      // that closes next month (August).
      expect(competenceFor(DateTime(2026, 7, 28), 25), DateTime(2026, 8, 1));
    });

    test('purchase on/before the closing day → this invoice month', () {
      expect(competenceFor(DateTime(2026, 7, 25), 25), DateTime(2026, 7, 1));
      expect(competenceFor(DateTime(2026, 7, 5), 25), DateTime(2026, 7, 1));
    });

    test('rolls the year over in December', () {
      expect(competenceFor(DateTime(2026, 12, 28), 25), DateTime(2027, 1, 1));
    });

    test('closing day clamps to short months', () {
      // Card closes on the 31st; February has no 31st, so it closes on the 28th.
      // A purchase on the 28th is on/before closing → February's invoice.
      expect(competenceFor(DateTime(2026, 2, 28), 31), DateTime(2026, 2, 1));
    });
  });

  group('Tx competence field', () {
    test('defaults to occurred_on when not provided', () {
      final tx = Tx(
        id: 't',
        categoryId: null,
        amount: 10,
        description: 'x',
        occurredOn: DateTime(2026, 7, 15),
        type: TxType.expense,
      );
      expect(tx.competenceDate, DateTime(2026, 7, 15));
    });

    test('fromMap falls back to occurred_on when competence_date is absent', () {
      final tx = Tx.fromMap({
        'id': 't',
        'category_id': null,
        'amount': 10,
        'description': 'x',
        'occurred_on': '2026-07-15',
        'type': 'expense',
      });
      expect(tx.competenceDate, DateTime(2026, 7, 15));
    });

    test('fromMap reads competence_date when present', () {
      final tx = Tx.fromMap({
        'id': 't',
        'category_id': null,
        'amount': 10,
        'description': 'x',
        'occurred_on': '2026-07-28',
        'competence_date': '2026-08-01',
        'type': 'expense',
      });
      expect(tx.competenceDate, DateTime(2026, 8, 1));
      expect(tx.occurredOn, DateTime(2026, 7, 28));
    });

    test('insertMap writes competence_date, defaulting to occurred_on', () {
      final map = Tx.insertMap(
        userId: 'u',
        categoryId: null,
        amount: 10,
        description: 'x',
        occurredOn: DateTime(2026, 7, 28),
        competenceDate: DateTime(2026, 8, 1),
        type: TxType.expense,
      );
      expect(map['competence_date'], '2026-08-01');
      expect(map['occurred_on'], '2026-07-28');

      final noComp = Tx.insertMap(
        userId: 'u',
        categoryId: null,
        amount: 10,
        description: 'x',
        occurredOn: DateTime(2026, 7, 15),
        type: TxType.expense,
      );
      expect(noComp['competence_date'], '2026-07-15');
    });
  });
}
