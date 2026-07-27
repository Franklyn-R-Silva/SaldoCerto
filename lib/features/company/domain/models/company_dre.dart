// Project imports:
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

/// One expense line of the DRE: a category name and its total for the period.
typedef DreLine = ({String label, double amount});

/// A simplified managerial income statement (DRE) for a period: gross revenue,
/// expenses grouped by category, and the resulting operating result. Taxes are
/// intentionally NOT deducted here — they are estimated separately on the
/// billing card and labeled "estimativa", so this stays a clean cash result.
class Dre {
  const Dre({required this.grossRevenue, required this.expensesByCategory, required this.totalExpenses});

  final double grossRevenue;
  final List<DreLine> expensesByCategory;
  final double totalExpenses;

  double get netResult => grossRevenue - totalExpenses;
}

/// Builds a [Dre] from the period's [settled] entries. Income sums to gross
/// revenue; expenses are grouped by category name via [categoryNames]
/// (id → name), falling back to [uncategorizedLabel]. Lines are sorted by
/// amount descending.
Dre buildDre(List<CompanyTx> settled, Map<String, String> categoryNames, {required String uncategorizedLabel}) {
  var gross = 0.0;
  final byCategory = <String, double>{};
  for (final t in settled) {
    if (t.isIncome) {
      gross += t.amount;
      continue;
    }
    final id = t.categoryId;
    final label = (id == null ? null : categoryNames[id]) ?? uncategorizedLabel;
    byCategory[label] = (byCategory[label] ?? 0) + t.amount;
  }
  final lines = <DreLine>[for (final e in byCategory.entries) (label: e.key, amount: e.value)]
    ..sort((a, b) => b.amount.compareTo(a.amount));
  final total = lines.fold<double>(0, (sum, l) => sum + l.amount);
  return Dre(grossRevenue: gross, expensesByCategory: lines, totalExpenses: total);
}
