// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/privacy/privacy_provider.dart';
import '../../../../core/widgets/info_hint.dart';
import '../../../budget/domain/budget_method.dart';
import '../../../budget/domain/category.dart';
import '../../../profile/data/profile_repository.dart';
import '../dashboard_providers.dart';

/// The 50/30/20 overview: three bars (Needs/Wants/Savings) showing spend vs
/// target (= share × recurring income: salary + recurring income, excluding
/// one-off logged income — see budgetBaseIncomeProvider). Hidden unless the
/// method is on and a salary is set.
class Method503020Section extends ConsumerWidget {
  const Method503020Section({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider).asData?.value;
    if (profile == null || !profile.uses503020 || profile.monthlySalary <= 0) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final buckets = ref.watch(bucketSummaryProvider);
    final isPrivate = ref.watch(privacyProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.pie_chart_outline_rounded,
                size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(l10n.method503020Title,
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(width: 6),
            InfoHint(
              title: l10n.info503020Title,
              message: l10n.info503020Body,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Column(
              children: [
                for (var i = 0; i < buckets.length; i++) ...[
                  _BucketBar(
                    summary: buckets[i],
                    label: _label(l10n, buckets[i].bucket),
                    isPrivate: isPrivate,
                  ),
                  if (i < buckets.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          ),
        ),
        // Bottom gap lives inside the section so a hidden section adds no space.
        const SizedBox(height: AppSpacing.md),
      ],
    );
  }

  String _label(AppLocalizations l10n, CategoryBucket b) => switch (b) {
        CategoryBucket.needs => l10n.bucketNeeds,
        CategoryBucket.wants => l10n.bucketWants,
        CategoryBucket.savings => l10n.bucketSavings,
      };
}

class _BucketBar extends StatelessWidget {
  const _BucketBar({
    required this.summary,
    required this.label,
    required this.isPrivate,
  });

  final BucketSummary summary;
  final String label;
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    // Overshooting Needs/Wants is bad (red); overshooting Savings is GOOD —
    // saving more than the 20% target is a win, so show it in the income green.
    final isSavings = summary.bucket == CategoryBucket.savings;
    final Color overColor = isSavings ? AppColors.income : AppColors.expense;
    final barColor = summary.over ? overColor : scheme.primary;
    final spentText =
        isPrivate ? Formatters.masked() : Formatters.money(summary.spent);
    final targetText =
        isPrivate ? Formatters.masked() : Formatters.money(summary.target);

    return Semantics(
      label: '$label: $spentText / $targetText',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                '$spentText / $targetText',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: summary.over ? overColor : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: summary.progress),
            duration: const Duration(milliseconds: 650),
            curve: Curves.easeOutCubic,
            builder: (context, val, _) => ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: val,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: barColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
