// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/privacy/privacy_provider.dart';
import '../../../../core/widgets/animations/animated_number.dart';
import '../../../../core/widgets/animations/animated_press_card.dart';
import '../../../../core/widgets/info_hint.dart';
import '../../../budget/domain/category_icons.dart';
import '../dashboard_providers.dart';

/// How many category tiles show before the list collapses behind "ver mais".
/// Keeps the dashboard scannable when a user has many categories, while still
/// surfacing the highest-spend ones (the list is sorted by spend desc).
const int _kBudgetCollapsedCount = 4;

class BudgetProgressSection extends ConsumerStatefulWidget {
  const BudgetProgressSection({super.key});

  @override
  ConsumerState<BudgetProgressSection> createState() =>
      _BudgetProgressSectionState();
}

class _BudgetProgressSectionState extends ConsumerState<BudgetProgressSection> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final all = ref.watch(categorySpendProvider);
    final theme = Theme.of(context);

    final spends = all.where((s) => s.hasLimit || s.spent > 0).toList()..sort((a, b) => b.spent.compareTo(a.spent));
    if (spends.isEmpty) return const SizedBox.shrink();

    final hasMore = spends.length > _kBudgetCollapsedCount;
    final visible = (_expanded || !hasMore)
        ? spends
        : spends.take(_kBudgetCollapsedCount).toList();
    final hiddenCount = spends.length - visible.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.donut_large_rounded, size: 20, color: theme.colorScheme.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(l10n.dashboardBudgetsByCategory, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(width: 6),
            InfoHint(
              title: l10n.infoBudgetsByCategoryTitle,
              message: l10n.infoBudgetsByCategoryBody,
              size: 16,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final s in visible)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _BudgetTile(spend: s),
          ),
        if (hasMore)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(
                _expanded
                    ? Icons.expand_less_rounded
                    : Icons.expand_more_rounded,
                size: 18,
              ),
              label: Text(_expanded
                  ? l10n.dashboardShowLess
                  : l10n.dashboardShowMore(hiddenCount)),
            ),
          ),
      ],
    );
  }
}

class _BudgetTile extends ConsumerWidget {
  const _BudgetTile({required this.spend});
  final CategorySpend spend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cat = spend.category;
    final color = Color(cat.colorValue);
    final isPrivate = ref.watch(privacyProvider);

    // Use the canonical getters so the tile respects rollover (available =
    // limit + rollover), staying consistent with the pie/insights.
    final pct = spend.hasLimit ? spend.progress : 0.0;
    final over = spend.overBudget;

    return AnimatedPressCard(
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(CategoryIcons.resolve(cat.iconKey), color: color, size: 20),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Text(
                      cat.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  AnimatedSwitcher(
                    duration: AppMotion.slow,
                    child: isPrivate
                        ? Text(
                            Formatters.masked(),
                            key: ValueKey('hidden_budget_${cat.id}'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: over ? AppColors.expense : null,
                            ),
                          )
                        : AnimatedNumber(
                            key: ValueKey('visible_budget_${cat.id}'),
                            value: spend.spent,
                            formatter: Formatters.money,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: over ? AppColors.expense : null,
                            ),
                          ),
                  ),
                ],
              ),
              if (spend.hasLimit) ...[
                const SizedBox(height: AppSpacing.md),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: pct),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 8,
                      backgroundColor: scheme.surfaceContainerHighest,
                      color: over ? AppColors.expense : color,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      // Show the EFFECTIVE budget (limit + rollover), not the
                      // bare limit: the bar and "% used" are measured against
                      // `available`, so the label must match or the percentage
                      // can't be verified (e.g. 70% shown against a "R$ 500"
                      // label whose real ceiling is R$ 650).
                      l10n.dashboardLimit(isPrivate
                          ? Formatters.masked()
                          : Formatters.money(spend.available)),
                      style: theme.textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Over-budget is otherwise signaled only by the red
                        // color; add a warning icon so it reads for colorblind
                        // users too (mirrors the categories screen's text cue).
                        if (over) ...[
                          const Icon(Icons.warning_amber_rounded,
                              size: 14, color: AppColors.expense),
                          const SizedBox(width: 3),
                        ],
                        Text(
                          l10n.dashboardPercentUsed((pct * 100).round()),
                          style: theme.textTheme.labelSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: over ? AppColors.expense : color,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
