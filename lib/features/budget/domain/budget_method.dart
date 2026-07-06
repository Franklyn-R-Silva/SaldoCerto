// Project imports:
import 'category.dart';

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
