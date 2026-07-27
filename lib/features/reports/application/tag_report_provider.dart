// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// One tag's total expense in the selected month.
class TagSpend {
  const TagSpend(this.tag, this.spent);
  final String tag;
  final double spent;
}

/// Pure aggregation of expenses by tag (descending). A transaction with several
/// tags counts fully under each; transfers and incomes are excluded. Pure so it
/// can be unit-tested without Riverpod.
List<TagSpend> tagSpendFrom(List<Tx> txs) {
  final byTag = <String, double>{};
  for (final t in txs) {
    if (t.type != TxType.expense || t.isTransfer) continue;
    for (final tag in t.tags) {
      byTag[tag] = (byTag[tag] ?? 0) + t.amount;
    }
  }
  return [for (final e in byTag.entries) TagSpend(e.key, e.value)]..sort((a, b) => b.spent.compareTo(a.spent));
}

/// Expenses aggregated by tag for the selected month. Reuses the month's
/// already-loaded transactions — no extra fetch.
final tagSpendProvider = Provider<List<TagSpend>>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? const <Tx>[];
  return tagSpendFrom(txs);
});

/// Total of all tagged expenses in the month (denominator for the shares).
final tagSpendTotalProvider = Provider<double>((ref) {
  return ref.watch(tagSpendProvider).fold<double>(0, (sum, t) => sum + t.spent);
});
