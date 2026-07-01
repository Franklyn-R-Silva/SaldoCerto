import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../budget/domain/category.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../profile/data/profile_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';

/// Total spent (expenses) in the selected month.
final totalSpentProvider = Provider<double>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? [];
  return txs
      .where((t) => t.type == TxType.expense)
      .fold<double>(0, (sum, t) => sum + t.amount);
});

/// Extra income logged as transactions in the selected month (on top of salary).
final extraIncomeProvider = Provider<double>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? [];
  return txs
      .where((t) => t.type == TxType.income)
      .fold<double>(0, (sum, t) => sum + t.amount);
});

/// Salary + extra income for the month.
final totalIncomeProvider = Provider<double>((ref) {
  final salary =
      ref.watch(profileProvider).asData?.value.monthlySalary ?? 0;
  return salary + ref.watch(extraIncomeProvider);
});

/// What's left: income minus what's been spent.
final remainingProvider = Provider<double>((ref) {
  return ref.watch(totalIncomeProvider) - ref.watch(totalSpentProvider);
});

/// Expense total per category id (null key = uncategorized).
final spentByCategoryProvider = Provider<Map<String?, double>>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? [];
  final map = <String?, double>{};
  for (final t in txs.where((t) => t.type == TxType.expense)) {
    map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
  }
  return map;
});

/// A category paired with how much has been spent against it this month.
class CategorySpend {
  const CategorySpend({required this.category, required this.spent});
  final Category category;
  final double spent;

  double get limit => category.monthlyLimit;
  double get remaining => limit - spent;
  double get progress =>
      limit <= 0 ? 0 : (spent / limit).clamp(0.0, 1.0).toDouble();
  bool get overBudget => limit > 0 && spent > limit;
}

/// Categories joined with their month-to-date spend, for the dashboard chart
/// and the budget list.
final categorySpendProvider = Provider<List<CategorySpend>>((ref) {
  final categories =
      ref.watch(categoriesControllerProvider).asData?.value ?? [];
  final spent = ref.watch(spentByCategoryProvider);
  return [
    for (final c in categories)
      CategorySpend(category: c, spent: spent[c.id] ?? 0),
  ];
});
