// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/reports/application/tag_report_provider.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

Tx _tx({
  required double amount,
  TxType type = TxType.expense,
  List<String> tags = const [],
  String? transferGroup,
}) =>
    Tx(
      id: 't',
      categoryId: null,
      amount: amount,
      description: '',
      occurredOn: DateTime(2026, 7, 10),
      type: type,
      tags: tags,
      transferGroup: transferGroup,
    );

void main() {
  group('tagSpendFrom', () {
    test('sums expenses per tag; a multi-tag tx counts under each; sorted desc',
        () {
      final result = tagSpendFrom([
        _tx(amount: 100, tags: ['mercado']),
        _tx(amount: 50, tags: ['mercado', 'casa']),
        _tx(amount: 200, tags: ['casa']),
      ]);
      expect(result.map((t) => t.tag).toList(), ['casa', 'mercado']);
      expect(result[0].spent, 250); // casa: 50 + 200
      expect(result[1].spent, 150); // mercado: 100 + 50
    });

    test('ignores incomes, transfers and untagged expenses', () {
      final result = tagSpendFrom([
        _tx(amount: 100, type: TxType.income, tags: ['salario']),
        _tx(amount: 80, tags: ['viagem'], transferGroup: 'g1'),
        _tx(amount: 30, tags: const []),
        _tx(amount: 40, tags: ['viagem']),
      ]);
      expect(result.length, 1);
      expect(result.single.tag, 'viagem');
      expect(result.single.spent, 40);
    });
  });
}
