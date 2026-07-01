// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/app_drawer.dart';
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

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Orçamento'),
        actions: [
          IconButton(
            tooltip: 'Nova categoria',
            icon: const Icon(Icons.add),
            onPressed: () => showCategoryFormSheet(context),
          ),
        ],
      ),
      body: categoriesAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: mapError(e).message,
          onRetry: () => ref.invalidate(categoriesControllerProvider),
        ),
        data: (categories) {
          if (categories.isEmpty) {
            return EmptyView(
              icon: Icons.pie_chart_outline,
              message: 'Nenhuma categoria ainda.\n'
                  'Crie categorias para organizar seus gastos.',
              action: FilledButton.icon(
                onPressed: () => showCategoryFormSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Nova categoria'),
              ),
            );
          }
          return Column(
            children: [
              const _BudgetSummaryHeader(),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: spends.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, i) => _CategoryTile(spend: spends[i]),
                ),
              ),
            ],
          );
        },
      ),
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

    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              label: 'Renda',
              value: salary,
              color: theme.colorScheme.onSurface,
            ),
          ),
          Expanded(
            child: _SummaryItem(
              label: 'Orçado',
              value: budgeted,
              color: theme.colorScheme.primary,
            ),
          ),
          Expanded(
            child: _SummaryItem(
              label: overAllocated ? 'Excedido' : 'A orçar',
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
        Text(label,
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(
          Formatters.moneyCompact(value),
          style: theme.textTheme.titleMedium
              ?.copyWith(fontWeight: FontWeight.w700, color: color),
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

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showCategoryFormSheet(context, existing: category),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    backgroundColor: color.withValues(alpha: 0.15),
                    child: Icon(CategoryIcons.resolve(category.iconKey),
                        color: color),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(category.name,
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600)),
                        Text(
                          hasLimit
                              ? '${Formatters.money(spend.spent)} de '
                                  '${Formatters.money(category.monthlyLimit)}'
                              : '${Formatters.money(spend.spent)} gasto '
                                  '(sem limite)',
                          style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                  _TileMenu(category: category),
                ],
              ),
              if (hasLimit) ...[
                const SizedBox(height: AppSpacing.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: spend.progress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: spend.overBudget ? AppColors.expense : color,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  spend.overBudget
                      ? 'Excedido em ${Formatters.money(spend.spent - spend.limit)}'
                      : 'Resta ${Formatters.money(spend.remaining)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: spend.overBudget
                        ? AppColors.expense
                        : theme.colorScheme.onSurfaceVariant,
                  ),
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
        PopupMenuItem(value: 'edit', child: Text('Editar')),
        PopupMenuItem(value: 'delete', child: Text('Excluir')),
      ],
    );
  }
}

Future<bool?> _confirmDelete(BuildContext context, String name) {
  return showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Excluir categoria'),
      content: Text('Excluir "$name"? Os lançamentos ligados a ela '
          'ficarão sem categoria.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir')),
      ],
    ),
  );
}
