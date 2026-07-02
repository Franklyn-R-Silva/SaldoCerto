// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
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
    final categoriesAsync = ref.watch(categoriesControllerProvider);
    final spends = ref.watch(categorySpendProvider);

    return categoriesAsync.when(
      loading: () => const LoadingView(),
      error: (e, _) => ErrorView(
        message: mapError(e).message,
        onRetry: () => ref.invalidate(categoriesControllerProvider),
      ),
      data: (categories) {
        if (categories.isEmpty) {
          return EmptyView(
            icon: Icons.pie_chart_outline_rounded,
            message: 'Nenhuma categoria ainda.\n'
                'Crie categorias para organizar seus gastos.',
            action: FilledButton.icon(
              onPressed: () => showCategoryFormSheet(context),
              icon: const Icon(Icons.add_rounded),
              label: const Text('Nova categoria'),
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
    final salary = ref.watch(salaryProvider);
    final budgeted = ref.watch(totalBudgetedProvider);
    final unbudgeted = ref.watch(unbudgetedProvider);
    final theme = Theme.of(context);
    final overAllocated = unbudgeted < 0;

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
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              label: 'Renda esperada',
              value: salary,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Expanded(
            child: _SummaryItem(
              label: 'Total orçado',
              value: budgeted,
              color: theme.colorScheme.primary,
            ),
          ),
          Expanded(
            child: _SummaryItem(
              label: overAllocated ? 'Excedido' : 'Livre a orçar',
              value: unbudgeted.abs(),
              color: overAllocated ? AppColors.expense : AppColors.income,
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  const _SummaryItem({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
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
    final theme = Theme.of(context);
    final category = spend.category;
    final color = Color(category.colorValue);
    final hasLimit = category.monthlyLimit > 0;
    final progress = spend.progress.clamp(0.0, 1.0).toDouble();

    return AnimatedPressCard(
      onTap: () => showCategoryFormSheet(context, existing: category),
      borderRadius: BorderRadius.circular(16),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                      borderRadius: BorderRadius.circular(12),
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
                              ? '${Formatters.money(spend.spent)} de '
                                  '${Formatters.money(category.monthlyLimit)}'
                              : '${Formatters.money(spend.spent)} gasto '
                                  '(sem limite)',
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
                          ? 'Excedido em ${Formatters.money(spend.spent - spend.limit)}'
                          : 'Resta ${Formatters.money(spend.remaining)}',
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
    return PopupMenuButton<String>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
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
            if (context.mounted) showErrorSnackBar(context, mapError(e).message);
          }
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit_outlined, size: 18),
              SizedBox(width: 8),
              Text('Editar'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 18),
              SizedBox(width: 8),
              Text('Excluir'),
            ],
          ),
        ),
      ],
    );
  }
}

Future<bool?> _confirmDelete(BuildContext context, String name) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Excluir categoria'),
      content: Text('Excluir "$name"? Os lançamentos ligados a ela '
          'ficarão sem categoria.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
        FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir')),
      ],
    ),
  );
}
