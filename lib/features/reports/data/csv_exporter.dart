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
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Builds the CSV matrix (header row + one row per transaction). Pure and
/// IO-free so it can be unit-tested and reused; [exportTransactionsCsv] wraps it
/// with encoding, file writing and sharing.
///
/// Amounts use the pt-BR decimal comma and the category is resolved by id
/// (unknown ids become an empty cell).
List<List<dynamic>> buildTransactionsCsvRows({
  required AppLocalizations l10n,
  required List<Tx> txs,
  required Map<String, Category> categories,
}) {
  return <List<dynamic>>[
    [l10n.exportColDate, l10n.exportColDescription, l10n.exportColCategory, l10n.exportColType, l10n.exportColAmount],
    for (final t in txs)
      [
        Formatters.date(t.occurredOn),
        t.description,
        categories[t.categoryId]?.name ?? '',
        // A transfer leg is neither income nor expense: label it so downstream
        // sums (Excel/Sheets) can filter it out instead of double-counting the
        // two equal legs as real spend/earn.
        t.isTransfer ? l10n.txTransfer : (t.type == TxType.expense ? l10n.txExpense : l10n.txIncome),
        // pt-BR decimal separator so Excel/Sheets read the number correctly.
        t.amount.toStringAsFixed(2).replaceAll('.', ','),
      ],
  ];
}

/// Builds a CSV of [txs] and opens the system share sheet (or a download on web).
Future<void> exportTransactionsCsv({
  required AppLocalizations l10n,
  required List<Tx> txs,
  required Map<String, Category> categories,
  required String fileName,
}) async {
  final rows = buildTransactionsCsvRows(l10n: l10n, txs: txs, categories: categories);
  // ';' matches pt-BR spreadsheets that use ',' as the decimal separator; the
  // UTF-8 BOM makes Excel read accents right (same as the backup CSV).
  final csvText = '\uFEFF${Csv(fieldDelimiter: ';').encode(rows)}';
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

  await SharePlus.instance.share(ShareParams(files: [file], text: l10n.exportCsvShareText));
}
