// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../app/theme/app_theme.dart';
import 'animations/shimmer_loading.dart';

/// A shimmer placeholder shaped like a list of tiles (leading icon + two text
/// lines), so the loading state of list screens matches their content instead
/// of the dashboard-shaped [LoadingView].
class ListSkeleton extends StatelessWidget {
  const ListSkeleton({super.key, this.rows = 7, this.showHeader = false});

  /// Number of placeholder rows.
  final int rows;

  /// Whether to show a wider header block above the rows (e.g. a summary card).
  final bool showHeader;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      physics: const NeverScrollableScrollPhysics(),
      children: [
        if (showHeader) ...const [
          ShimmerLoading(
              height: 90,
              borderRadius: BorderRadius.all(Radius.circular(18))),
          SizedBox(height: AppSpacing.md),
        ],
        for (var i = 0; i < rows; i++) ...const [
          _SkeletonRow(),
          SizedBox(height: AppSpacing.sm),
        ],
      ],
    );
  }
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadii.lg),
      ),
      child: const Row(
        children: [
          ShimmerLoading(
              width: 40,
              height: 40,
              borderRadius: BorderRadius.all(Radius.circular(AppRadii.sm))),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ShimmerLoading(width: 160, height: 12),
                SizedBox(height: 8),
                ShimmerLoading(width: 90, height: 10),
              ],
            ),
          ),
          SizedBox(width: AppSpacing.md),
          ShimmerLoading(width: 56, height: 14),
        ],
      ),
    );
  }
}
