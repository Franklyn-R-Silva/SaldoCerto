// Dart imports:
import 'dart:io';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;

// Package imports:
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../../l10n/app_localizations.dart';
import '../../budget/domain/category.dart';
import '../../transactions/domain/transaction.dart';

/// Builds a PDF report of [txs] (with a summary header) and opens the system
/// share sheet (or a download on web). Mirrors [exportTransactionsCsv].
Future<void> exportTransactionsPdf({
  required AppLocalizations l10n,
  required List<Tx> txs,
  required Map<String, Category> categories,
  required String title,
  required String fileName,
}) async {
  final doc = pw.Document();

  // Transfers move money between accounts — they are neither income nor
  // expense, so they must not inflate the summary totals (each transfer writes
  // two equal legs). This mirrors the dashboard/reports providers, which all
  // exclude `isTransfer` from spend/earn figures.
  final expense = txs
      .where((t) => t.type == TxType.expense && !t.isTransfer)
      .fold<double>(0, (s, t) => s + t.amount);
  final income = txs
      .where((t) => t.type == TxType.income && !t.isTransfer)
      .fold<double>(0, (s, t) => s + t.amount);

  pw.Widget stat(String label, String value) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
          pw.SizedBox(height: 2),
          pw.Text(value,
              style: const pw.TextStyle(
                  fontSize: 13, fontWeight: pw.FontWeight.bold)),
        ],
      );

  doc.addPage(
    pw.MultiPage(
      pageFormat: PdfPageFormat.a4,
      margin: const pw.EdgeInsets.all(28),
      header: (context) => pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text('SaldoCerto',
              style: const pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: PdfColor.fromInt(0xFF1E8E5A))),
          pw.Text(title, style: const pw.TextStyle(fontSize: 11, color: PdfColors.grey700)),
          pw.SizedBox(height: 12),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              stat(l10n.reportsIncome, Formatters.money(income)),
              stat(l10n.reportsExpenses, Formatters.money(expense)),
              stat(l10n.reportsBalance, Formatters.money(income - expense)),
              stat(l10n.exportStatCount, '${txs.length}'),
            ],
          ),
          pw.SizedBox(height: 12),
          pw.Divider(),
        ],
      ),
      build: (context) => [
        pw.TableHelper.fromTextArray(
          headerStyle:
              const pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10),
          cellStyle: const pw.TextStyle(fontSize: 9),
          headerDecoration:
              const pw.BoxDecoration(color: PdfColor.fromInt(0xFFE8F5EE)),
          cellAlignments: {
            0: pw.Alignment.centerLeft,
            1: pw.Alignment.centerLeft,
            2: pw.Alignment.centerLeft,
            3: pw.Alignment.centerLeft,
            4: pw.Alignment.centerRight,
          },
          headers: [
            l10n.exportColDate,
            l10n.exportColDescription,
            l10n.exportColCategory,
            l10n.exportColType,
            l10n.exportColAmount,
          ],
          data: [
            for (final t in txs)
              [
                Formatters.date(t.occurredOn),
                t.description,
                categories[t.categoryId]?.name ?? '',
                t.isTransfer
                    ? l10n.txTransfer
                    : (t.type == TxType.expense ? l10n.txExpense : l10n.txIncome),
                Formatters.money(t.amount),
              ],
          ],
        ),
      ],
    ),
  );

  final bytes = await doc.save();

  final XFile file;
  if (kIsWeb) {
    file = XFile.fromData(bytes, name: fileName, mimeType: 'application/pdf');
  } else {
    final dir = await getTemporaryDirectory();
    final path = '${dir.path}/$fileName';
    await File(path).writeAsBytes(bytes);
    file = XFile(path, mimeType: 'application/pdf', name: fileName);
  }

  await SharePlus.instance.share(
    ShareParams(files: [file], text: l10n.exportPdfShareText),
  );
}
