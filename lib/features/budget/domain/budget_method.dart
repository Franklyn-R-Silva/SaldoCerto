// Project imports:
import 'category.dart';

/// Best-guess bucket for a category from its icon key, used to pre-classify
/// existing categories when a user turns the method on. Wants covers leisure/
/// shopping; savings covers savings; everything else defaults to needs. The
/// user can adjust any category afterwards in its form.
CategoryBucket bucketForIcon(String iconKey) {
  switch (iconKey) {
    // Discretionary categories (keys defined in CategoryIcons).
    case 'entertainment':
    case 'shopping':
    case 'travel':
      return CategoryBucket.wants;
    case 'savings':
      return CategoryBucket.savings;
    // home, food, transport, health, bills, education, pets, category → needs.
    default:
      return CategoryBucket.needs;
  }
}

/// The 50/30/20 rule: share of net income allocated to each bucket.
const kBucketShare = <CategoryBucket, double>{
  CategoryBucket.needs: 0.5,
  CategoryBucket.wants: 0.3,
  CategoryBucket.savings: 0.2,
};

/// One bucket's spend against its 50/30/20 target for the month.
class BucketSummary {
  const BucketSummary({
    required this.bucket,
    required this.spent,
    required this.target,
  });

  final CategoryBucket bucket;

  /// Total spent across the categories in this bucket.
  final double spent;

  /// Target for the month = share × income.
  final double target;

  double get progress =>
      target <= 0 ? 0 : (spent / target).clamp(0.0, 1.0).toDouble();

  bool get over => target > 0 && spent > target;

  double get remaining => target - spent;
}

/// Builds the three bucket summaries (needs/wants/savings, always in that order)
/// from the per-bucket spend and the net income. Pure so it can be unit-tested
/// without Riverpod; the provider feeds it the aggregated spend.
List<BucketSummary> summarize503020({
  required double income,
  required Map<CategoryBucket, double> spentByBucket,
}) {
  return [
    for (final bucket in CategoryBucket.values)
      BucketSummary(
        bucket: bucket,
        spent: spentByBucket[bucket] ?? 0,
        target: (kBucketShare[bucket] ?? 0) * income,
      ),
  ];
}

/// Suggests a monthly limit for each category that currently has NONE (limit 0),
/// spreading the part of the salary that isn't already budgeted. Never touches a
/// limit the user already set — returns `id -> suggested limit` only for the
/// categories that should change. Pure so it can be unit-tested.
///
/// With [uses503020] on, distribution respects each bucket's share of the salary
/// (50% needs / 30% wants); a category with no bucket falls back to needs.
/// Savings categories are deliberately skipped — a spending cap on money you mean
/// to save makes no sense (the 20% is a target, tracked by the bucket, not a
/// limit). Without the method, the unbudgeted salary is split evenly across the
/// empty categories. Amounts are rounded to whole units.
Map<String, double> suggestCategoryLimits({
  required double salary,
  required bool uses503020,
  required List<Category> categories,
}) {
  if (salary <= 0 || categories.isEmpty) return const {};
  final result = <String, double>{};

  void fill(List<Category> group, double target) {
    final empty = group.where((c) => c.monthlyLimit <= 0).toList();
    if (empty.isEmpty) return;
    final alreadySet = group
        .where((c) => c.monthlyLimit > 0)
        .fold<double>(0, (s, c) => s + c.monthlyLimit);
    final available = target - alreadySet;
    if (available <= 0) return;
    final per = (available / empty.length).roundToDouble();
    if (per <= 0) return;
    for (final c in empty) {
      result[c.id] = per;
    }
  }

  if (uses503020) {
    // Only Needs and Wants get a limit; Savings is a target, not a cap.
    for (final bucket in [CategoryBucket.needs, CategoryBucket.wants]) {
      final group = categories
          .where((c) => (c.bucket ?? CategoryBucket.needs) == bucket)
          .toList();
      fill(group, (kBucketShare[bucket] ?? 0) * salary);
    }
  } else {
    fill(categories, salary);
  }
  return result;
}
