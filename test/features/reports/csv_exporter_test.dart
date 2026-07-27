// Flutter imports:
import 'package:flutter/widgets.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/reports/data/csv_exporter.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

Tx _tx({
  required String id,
  required String categoryId,
  required double amount,
  required String description,
  required DateTime on,
  required TxType type,
}) =>
    Tx.fromMap({
      'id': id,
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'occurred_on': Formatters.isoDate(on),
      'type': type == TxType.expense ? 'expense' : 'income',
    });

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppLocalizations l10n;

  setUpAll(() async {
    await initializeDateFormatting('pt_BR');
    l10n = await AppLocalizations.delegate.load(const Locale('pt'));
  });

  final categories = {
    'c1': const Category(
        id: 'c1',
        name: 'Alimentação',
        colorValue: 0,
        iconKey: 'food',
        monthlyLimit: 0),
  };

  test('first row is the localized header', () {
    final rows = buildTransactionsCsvRows(
        l10n: l10n, txs: const [], categories: categories);
    expect(rows.single, [
      l10n.exportColDate,
      l10n.exportColDescription,
      l10n.exportColCategory,
      l10n.exportColType,
      l10n.exportColAmount,
    ]);
  });

  test('formats amount with a pt-BR decimal comma and two places', () {
    final rows = buildTransactionsCsvRows(
      l10n: l10n,
      txs: [
        _tx(
            id: 't1',
            categoryId: 'c1',
            amount: 1234.5,
            description: 'Mercado',
            on: DateTime(2026, 3, 15),
            type: TxType.expense),
      ],
      categories: categories,
    );
    expect(rows[1][4], '1234,50');
  });

  test('resolves the category name, and blanks an unknown id', () {
    final rows = buildTransactionsCsvRows(
      l10n: l10n,
      txs: [
        _tx(
            id: 't1',
            categoryId: 'c1',
            amount: 10,
            description: 'a',
            on: DateTime(2026, 3, 15),
            type: TxType.expense),
        _tx(
            id: 't2',
            categoryId: 'missing',
            amount: 10,
            description: 'b',
            on: DateTime(2026, 3, 16),
            type: TxType.income),
      ],
      categories: categories,
    );
    expect(rows[1][2], 'Alimentação');
    expect(rows[2][2], '');
  });

  test('labels the type and formats the date via Formatters', () {
    final rows = buildTransactionsCsvRows(
      l10n: l10n,
      txs: [
        _tx(
            id: 't1',
            categoryId: 'c1',
            amount: 10,
            description: 'a',
            on: DateTime(2026, 3, 15),
            type: TxType.expense),
        _tx(
            id: 't2',
            categoryId: 'c1',
            amount: 10,
            description: 'b',
            on: DateTime(2026, 3, 16),
            type: TxType.income),
      ],
      categories: categories,
    );
    expect(rows[1][3], l10n.txExpense);
    expect(rows[2][3], l10n.txIncome);
    expect(rows[1][0], Formatters.date(DateTime(2026, 3, 15)));
  });

  test('labels both legs of a transfer as Transferência, not income/expense',
      () {
    // A transfer writes two equal legs (expense on source, income on dest)
    // sharing a transfer_group. Neither leg is real spend/earn, so both must be
    // labeled so a downstream sum can exclude them instead of double-counting.
    Tx leg(String id, TxType type) => Tx.fromMap({
          'id': id,
          'category_id': null,
          'amount': 500.0,
          'description': 'Transferência',
          'occurred_on': Formatters.isoDate(DateTime(2026, 3, 15)),
          'type': type == TxType.expense ? 'expense' : 'income',
          'transfer_group': 'g1',
        });

    final rows = buildTransactionsCsvRows(
      l10n: l10n,
      txs: [leg('t1', TxType.expense), leg('t2', TxType.income)],
      categories: categories,
    );

    expect(rows[1][3], l10n.txTransfer);
    expect(rows[2][3], l10n.txTransfer);
    expect(rows[1][3], isNot(l10n.txExpense));
    expect(rows[2][3], isNot(l10n.txIncome));
  });
}
