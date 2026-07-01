// Dart imports:
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;

// Package imports:
import 'package:csv/csv.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../budget/domain/category.dart';
import '../../transactions/domain/transaction.dart';

/// Builds a CSV of [txs] and opens the system share sheet (or a download on web).
Future<void> exportTransactionsCsv({
  required List<Tx> txs,
  required Map<String, Category> categories,
  required String fileName,
}) async {
  final rows = <List<dynamic>>[
    ['Data', 'Descrição', 'Categoria', 'Tipo', 'Valor'],
    for (final t in txs)
      [
        Formatters.date(t.occurredOn),
        t.description,
        categories[t.categoryId]?.name ?? '',
        t.type == TxType.expense ? 'Despesa' : 'Receita',
        // pt-BR decimal separator so Excel/Sheets read the number correctly.
        t.amount.toStringAsFixed(2).replaceAll('.', ','),
      ],
  ];
  // ';' matches pt-BR spreadsheets that use ',' as the decimal separator.
  final csvText = Csv(fieldDelimiter: ';').encode(rows);
  final bytes = Uint8List.fromList(utf8.encode(csvText));

  final XFile file;
  if (kIsWeb) {
    file = XFile.fromData(bytes, name: fileName, mimeType: 'text/csv');
  } else {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/$fileName';
    await File(path).writeAsBytes(bytes);
    file = XFile(path, mimeType: 'text/csv', name: fileName);
  }

  await SharePlus.instance.share(
    ShareParams(files: [file], text: 'Lançamentos — SaldoCerto'),
  );
}
