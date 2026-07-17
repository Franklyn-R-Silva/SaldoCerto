// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/list_skeleton.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/state_views.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../domain/category.dart';
import '../domain/category_icons.dart';
import 'categories_controller.dart';
import 'category_form_sheet.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final categoriesAsync = ref.watch(categoriesControllerProvider);
    // Surface problems first: over-budget categories on top, then by spend
    // (highest first) so the biggest movements are immediately visible. The
    // spend-desc secondary key matches the dashboard budget section's order.
    final spends = [...ref.watch(categorySpendProvider)]..sort((a, b) {
        if (a.overBudget != b.overBudget) return a.overBudget ? -1 : 1;
        return b.spent.compareTo(a.spent);
      });

    return AsyncValueView(
      value: categoriesAsync,
      onRetry: () => ref.invalidate(categoriesControllerProvider),
      loading: const ListSkeleton(showHeader: true),
      data: (categories) {
        if (categories.isEmpty) {
          return EmptyView(
            icon: Icons.pie_chart_outline_rounded,
            message: l10n.budgetEmptyMessage,
            action: FilledButton.icon(
              onPressed: () => showCategoryFormSheet(context),
              icon: const Icon(Icons.add_rounded),
              label: Text(l10n.budgetNewCategory),
            ),
          );
        }
        return Column(
          children: [
            const StaggeredItem(
              index: 0,
              child: _BudgetSummaryHeader(),
            ),
            const Divider(height: 1),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: spends.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) => StaggeredItem(
                  index: i + 1,
                  child: _CategoryTile(spend: spends[i]),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Salary vs. how much of it has been allocated to category limits.
class _BudgetSummaryHeader extends ConsumerWidget {
  const _BudgetSummaryHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final salary = ref.watch(salaryProvider);
    final budgeted = ref.watch(totalBudgetedProvider);
    final unbudgeted = ref.watch(unbudgetedProvider);
    final theme = Theme.of(context);
    final overAllocated = unbudgeted < 0;
    final categories =
        ref.watch(categoriesControllerProvider).asData?.value ?? const [];
    // Offer the one-tap distribution only when there's a salary to spread and at
    // least one category still without a limit (the actionable state).
    final showSuggest =
        salary > 0 && categories.any((c) => c.monthlyLimit <= 0);

    return Container(
      margin: const EdgeInsets.all(AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryItem(
                  label: l10n.budgetExpectedIncome,
                  value: salary,
                  color: theme.colorScheme.onSurface,
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: l10n.budgetTotalBudgeted,
                  value: budgeted,
                  color: theme.colorScheme.primary,
                  infoTitle: l10n.infoTotalBudgetedTitle,
                  infoMessage: l10n.infoTotalBudgetedBody,
                ),
              ),
              Expanded(
                child: _SummaryItem(
                  label: overAllocated
                      ? l10n.budgetExceeded
                      : l10n.budgetFreeToBudget,
                  value: unbudgeted.abs(),
                  color: overAllocated ? AppColors.expense : AppColors.income,
                  infoTitle: l10n.infoUnbudgetedTitle,
                  infoMessage: l10n.infoUnbudgetedBody,
                ),
              ),
            ],
          ),
          if (showSuggest) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => _suggestLimits(context, ref),
              icon: const Icon(Icons.auto_awesome_rounded, size: 18),
              label: Text(l10n.budgetSuggestLimitsButton),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _suggestLimits(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        title: Text(l10n.budgetSuggestLimitsTitle),
        content: Text(l10n.budgetSuggestLimitsBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.budgetSuggestLimitsConfirm),
          ),
        ],
      ),
    );
    if (ok != true || !context.mounted) return;
    final count = await ref
        .read(categoriesControllerProvider.notifier)
        .applySuggestedLimits();
    if (!context.mounted) return;
    if (count > 0) {
      showSuccessSnackBar(context, l10n.budgetSuggestLimitsDone(count));
    } else {
      showErrorSnackBar(context, l10n.budgetSuggestLimitsNothing);
    }
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
    this.infoTitle,
    this.infoMessage,
  });

  final String label;
  final double value;
  final Color color;

  /// Optional plain-language explainer shown as an (i) next to the label.
  final String? infoTitle;
  final String? infoMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final labelStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w600,
    );
    return Column(
      children: [
        if (infoTitle != null && infoMessage != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(label,
                    style: labelStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
              ),
              const SizedBox(width: 3),
              InfoHint(title: infoTitle!, message: infoMessage!, size: 14),
            ],
          )
        else
          Text(
            label,
            style: labelStyle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        const SizedBox(height: 4),
        AnimatedNumber(
          value: value,
          formatter: Formatters.moneyCompact,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _CategoryTile extends ConsumerWidget {
  const _CategoryTile({required this.spend});
  final CategorySpend spend;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final category = spend.category;
    final color = Color(category.colorValue);
    final hasLimit = category.monthlyLimit > 0;
    final progress = spend.progress.clamp(0.0, 1.0).toDouble();

    return AnimatedPressCard(
      onTap: () => showCategoryFormSheet(context, existing: category),
      borderRadius: BorderRadius.circular(AppRadii.lg),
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
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                    child: Icon(CategoryIcons.resolve(category.iconKey),
                        color: color, size: 22),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            )),
                        const SizedBox(height: 2),
                        Text(
                          hasLimit
                              ? l10n.budgetSpentOfLimit(
                                  Formatters.money(spend.spent),
                                  Formatters.money(category.monthlyLimit),
                                )
                              : l10n.budgetSpentNoLimit(
                                  Formatters.money(spend.spent),
                                ),
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                  ),
                  _TileMenu(category: category),
                ],
              ),
              if (hasLimit) ...[
                const SizedBox(height: AppSpacing.md),
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0, end: progress),
                  duration: const Duration(milliseconds: 650),
                  curve: Curves.easeOutCubic,
                  builder: (context, val, _) => ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: val,
                      minHeight: 8,
                      backgroundColor:
                          theme.colorScheme.surfaceContainerHighest,
                      color: spend.overBudget ? AppColors.expense : color,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      spend.overBudget
                          ? l10n.budgetExceededBy(
                              Formatters.money(spend.spent - spend.limit),
                            )
                          : l10n.budgetRemaining(
                              Formatters.money(spend.remaining),
                            ),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: spend.overBudget
                            ? AppColors.expense
                            : theme.colorScheme.onSurfaceVariant,
                        fontWeight: spend.overBudget
                            ? FontWeight.w700
                            : FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${(progress * 100).round()}%',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: spend.overBudget ? AppColors.expense : color,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                if (spend.rollover > 0) ...[
                  const SizedBox(height: 4),
                  Text(
                    l10n.budgetRolloverBadge(Formatters.money(spend.rollover)),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: AppColors.income,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _TileMenu extends ConsumerWidget {
  const _TileMenu({required this.category});
  final Category category;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return PopupMenuButton<String>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      onSelected: (value) async {
        if (value == 'edit') {
          await showCategoryFormSheet(context, existing: category);
        } else if (value == 'delete') {
          final ok = await _confirmDelete(context, category.name);
          if (ok != true) return;
          try {
            await ref
                .read(categoriesControllerProvider.notifier)
                .remove(category.id);
          } catch (e) {
            if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
          }
        }
      },
      itemBuilder: (_) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              const Icon(Icons.edit_outlined, size: 18),
              const SizedBox(width: 8),
              Text(l10n.budgetEdit),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              const Icon(Icons.delete_outline_rounded, size: 18),
              const SizedBox(width: 8),
              Text(l10n.commonDelete),
            ],
          ),
        ),
      ],
    );
  }
}

Future<bool?> _confirmDelete(BuildContext context, String name) {
  final l10n = AppLocalizations.of(context);
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
      title: Text(l10n.budgetDeleteCategoryTitle),
      content: Text(l10n.budgetDeleteCategoryConfirm(name)),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete)),
      ],
    ),
  );
}
