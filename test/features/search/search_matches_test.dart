// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/search/application/search_controller.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

Tx _tx({
  TxType type = TxType.expense,
  String? accountId,
  String? categoryId,
  String description = 'Café da manhã',
  double amount = 12.5,
}) =>
    Tx(
      id: '1',
      categoryId: categoryId,
      amount: amount,
      description: description,
      occurredOn: DateTime(2026, 7, 1),
      type: type,
      accountId: accountId,
    );

void main() {
  group('searchMatches — facets', () {
    test('an empty filter matches anything', () {
      expect(searchMatches(const SearchFilterState(), _tx()), isTrue);
    });

    test('type filter keeps only the matching type', () {
      const filter = SearchFilterState(type: TxType.income);
      expect(searchMatches(filter, _tx(type: TxType.income)), isTrue);
      expect(searchMatches(filter, _tx(type: TxType.expense)), isFalse);
    });

    test('account filter must match exactly', () {
      const filter = SearchFilterState(accountId: 'a1');
      expect(searchMatches(filter, _tx(accountId: 'a1')), isTrue);
      expect(searchMatches(filter, _tx(accountId: 'a2')), isFalse);
      expect(searchMatches(filter, _tx()), isFalse); // null account
    });

    test('category filter must match exactly', () {
      const filter = SearchFilterState(categoryId: 'c1');
      expect(searchMatches(filter, _tx(categoryId: 'c1')), isTrue);
      expect(searchMatches(filter, _tx(categoryId: 'c2')), isFalse);
    });
  });

  group('searchMatches — query', () {
    test('matches the description case-insensitively', () {
      const filter = SearchFilterState(query: 'café');
      expect(searchMatches(filter, _tx(description: 'CAFÉ especial')), isTrue);
    });

    test('matches the amount formatted with two decimals', () {
      const filter = SearchFilterState(query: '12.50');
      expect(searchMatches(filter, _tx(amount: 12.5)), isTrue);
    });

    test('no match in either description or amount fails', () {
      const filter = SearchFilterState(query: 'aluguel');
      expect(searchMatches(filter, _tx(description: 'mercado', amount: 30)),
          isFalse);
    });
  });

  test('facets and query are ANDed together', () {
    const filter = SearchFilterState(type: TxType.income, query: 'salário');
    expect(
      searchMatches(filter, _tx(type: TxType.income, description: 'Salário')),
      isTrue,
    );
    // Right query, wrong type → excluded.
    expect(
      searchMatches(filter, _tx(type: TxType.expense, description: 'Salário')),
      isFalse,
    );
  });
}
