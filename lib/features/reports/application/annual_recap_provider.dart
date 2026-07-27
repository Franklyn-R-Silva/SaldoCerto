// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// A year's numbers: totals, per-month spend, and the spend broken down by
/// category id and by tag (the screen maps ids/tags to names, colors and a top-N).
class AnnualRecap {
  const AnnualRecap({
    required this.year,
    required this.income,
    required this.expense,
    required this.monthlySpent,
    required this.byCategoryId,
    required this.byTag,
  });

  final int year;
  final double income;
  final double expense;

  /// Expense per calendar month, index 0 = January … 11 = December.
  final List<double> monthlySpent;
  final Map<String?, double> byCategoryId;
  final Map<String, double> byTag;

  /// Share of income that wasn't spent (can be negative if overspent).
  double get savingsRate => income <= 0 ? 0 : ((income - expense) / income).clamp(-1.0, 1.0);

  bool get isEmpty => income == 0 && expense == 0;

  /// Index (0–11) of the highest-spend month, or -1 when nothing was spent.
  int get topSpentMonth {
    var best = -1;
    var max = 0.0;
    for (var i = 0; i < monthlySpent.length; i++) {
      if (monthlySpent[i] > max) {
        max = monthlySpent[i];
        best = i;
      }
    }
    return best;
  }
}

/// Pure yearly aggregation (excludes transfers; only [year]'s rows). Pure so it
/// can be unit-tested without Riverpod.
AnnualRecap buildAnnualRecap(int year, List<Tx> txs) {
  final monthly = List<double>.filled(12, 0);
  final byCat = <String?, double>{};
  final byTag = <String, double>{};
  var income = 0.0;
  var expense = 0.0;

  for (final t in txs) {
    // Bucket by competence (invoice month), matching the dashboard and every
    // other monthly aggregate. A card purchase after the closing day counts in
    // its invoice month, so totals here stay consistent with the month views.
    if (t.isTransfer || t.competenceDate.year != year) continue;
    if (t.type == TxType.income) {
      income += t.amount;
      continue;
    }
    expense += t.amount;
    monthly[t.competenceDate.month - 1] += t.amount;
    byCat[t.categoryId] = (byCat[t.categoryId] ?? 0) + t.amount;
    for (final tag in t.tags) {
      byTag[tag] = (byTag[tag] ?? 0) + t.amount;
    }
  }

  return AnnualRecap(
    year: year,
    income: income,
    expense: expense,
    monthlySpent: monthly,
    byCategoryId: byCat,
    byTag: byTag,
  );
}

/// The recap for [year]. Fetches the whole year via
/// [TransactionRepository.fetchBetween] and aggregates it.
final annualRecapProvider = FutureProvider.family<AnnualRecap, int>((ref, year) async {
  ref.watch(transactionsControllerProvider); // refresh on transaction changes
  final repo = ref.watch(transactionRepositoryProvider);
  // fetchBetween filters by occurred_on, but we bucket by competence, which can
  // roll a late-December purchase into the next January. Widen the window by a
  // month on each side so those boundary rows are fetched; buildAnnualRecap then
  // keeps only the ones whose competence actually falls in [year].
  final txs = await repo.fetchBetween(DateTime(year - 1, 12), DateTime(year + 1, 2));
  return buildAnnualRecap(year, txs);
});
