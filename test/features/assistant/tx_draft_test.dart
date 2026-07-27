// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/assistant/domain/models/tx_draft.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

void main() {
  test('fromMap parses numeric amount, date and type', () {
    final d = TxDraft.fromMap({
      'type': 'expense',
      'amount': 14.9,
      'description': 'Pastel',
      'date': '2026-07-11',
      'categoryId': 'c1',
      'accountId': 'a1',
    });
    expect(d.amount, 14.9);
    expect(d.txType, TxType.expense);
    expect(d.date, DateTime(2026, 7, 11));
    expect(d.description, 'Pastel');
    expect(d.categoryId, 'c1');
    expect(d.isComplete, isTrue);
  });

  test('fromMap accepts amount as string and trims the description', () {
    final d = TxDraft.fromMap({
      'type': 'income',
      'amount': '20',
      'description': '  Salário ',
      'date': '2026-07-01',
    });
    expect(d.amount, 20);
    expect(d.txType, TxType.income);
    expect(d.description, 'Salário');
    // Income never needs a category → complete without one.
    expect(d.isComplete, isTrue);
  });

  test('zero/missing amount and missing category are incomplete', () {
    final noAmount = TxDraft.fromMap({
      'type': 'expense',
      'amount': 0,
      'description': 'x',
      'date': '2026-07-01',
      'categoryId': 'c1',
    });
    expect(noAmount.amount, isNull); // amount <= 0 is dropped
    expect(noAmount.isComplete, isFalse);

    final noCategory = TxDraft.fromMap({
      'type': 'expense',
      'amount': 5,
      'description': 'x',
      'date': '2026-07-01',
    });
    expect(noCategory.isComplete, isFalse); // an expense needs a category
  });

  test('toMap omits null fields and keeps the ISO date', () {
    final d = TxDraft.fromMap({
      'type': 'expense',
      'amount': 5,
      'description': 'x',
      'date': '2026-07-01',
    });
    final m = d.toMap();
    expect(m['date'], '2026-07-01');
    expect(m['amount'], 5);
    expect(m.containsKey('categoryId'), isFalse);
    expect(m.containsKey('accountId'), isFalse);
  });
}
