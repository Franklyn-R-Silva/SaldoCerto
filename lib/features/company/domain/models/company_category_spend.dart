// Project imports:
import 'package:saldocerto/features/company/domain/models/company_category.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

/// A company category paired with how much was spent against it in the selected
/// month. Progress/over-budget are derived from the category's [monthlyLimit]
/// so the UI stays presentational.
class CompanyCategorySpend {
  const CompanyCategorySpend({required this.category, required this.spent});

  final CompanyCategory category;
  final double spent;

  double? get limit => category.monthlyLimit;

  /// A limit is only meaningful when set and positive.
  bool get hasLimit => (category.monthlyLimit ?? 0) > 0;

  /// Fraction of the limit consumed (0..1). 0 when there is no limit.
  double get progress {
    final l = category.monthlyLimit;
    if (l == null || l <= 0) return 0;
    return (spent / l).clamp(0.0, 1.0);
  }

  /// True when spending has passed a set limit.
  bool get overBudget {
    final l = category.monthlyLimit;
    return l != null && l > 0 && spent > l;
  }
}

/// Spent-per-category over [settled] (settled expenses only), joined to
/// [categories]. Every category is returned (even at zero spend, so its limit
/// still shows), sorted by spend descending. Pure so it is unit-testable.
List<CompanyCategorySpend> buildCategorySpend(List<CompanyCategory> categories, List<CompanyTx> settled) {
  final byCat = <String, double>{};
  for (final t in settled) {
    if (!t.isExpense) continue;
    final cid = t.categoryId;
    if (cid == null) continue;
    byCat[cid] = (byCat[cid] ?? 0) + t.amount;
  }
  return [for (final c in categories) CompanyCategorySpend(category: c, spent: byCat[c.id] ?? 0)]
    ..sort((a, b) => b.spent.compareTo(a.spent));
}
