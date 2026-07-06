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
