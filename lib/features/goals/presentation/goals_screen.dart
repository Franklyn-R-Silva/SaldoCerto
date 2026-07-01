// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/state_views.dart';
import '../domain/savings_goal.dart';
import 'goal_form_sheet.dart';
import 'goals_controller.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Metas de economia')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showGoalFormSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Nova meta'),
      ),
      body: goalsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: mapError(e).message,
          onRetry: () => ref.invalidate(goalsControllerProvider),
        ),
        data: (goals) {
          if (goals.isEmpty) {
            return EmptyView(
              icon: Icons.savings_outlined,
              message: 'Nenhuma meta ainda.\n'
                  'Crie uma meta para guardar o que sobra do salário.',
              action: FilledButton.icon(
                onPressed: () => showGoalFormSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Nova meta'),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
            itemCount: goals.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, i) => _GoalCard(goal: goals[i]),
          );
        },
      ),
    );
  }
}

class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.goal});
  final SavingsGoal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor:
                      AppColors.income.withValues(alpha: 0.15),
                  child: Icon(
                    goal.achieved ? Icons.check : Icons.savings_outlined,
                    color: AppColors.income,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Text(goal.name,
                      style: theme.textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                ),
                _GoalMenu(goal: goal),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: goal.progress,
                minHeight: 8,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
                color: AppColors.income,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    '${Formatters.money(goal.savedAmount)} de '
                    '${Formatters.money(goal.targetAmount)}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  goal.achieved
                      ? 'Concluída!'
                      : 'Faltam ${Formatters.money(goal.remaining)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: goal.achieved
                        ? AppColors.income
                        : theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.tonalIcon(
                onPressed: () => showDepositSheet(context, goal),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Guardar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GoalMenu extends ConsumerWidget {
  const _GoalMenu({required this.goal});
  final SavingsGoal goal;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return PopupMenuButton<String>(
      onSelected: (value) async {
        if (value == 'edit') {
          await showGoalFormSheet(context, existing: goal);
        } else if (value == 'delete') {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: const Text('Excluir meta'),
              content: Text('Excluir "${goal.name}"?'),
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
          if (ok != true) return;
          try {
            await ref.read(goalsControllerProvider.notifier).remove(goal.id);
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
