// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/purchases/premium_access.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/list_skeleton.dart';
import '../../../core/widgets/state_views.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../settings/presentation/premium_screen.dart';
import '../domain/goal_pace.dart';
import '../domain/savings_goal.dart';
import 'emergency_fund_provider.dart';
import 'goal_form_sheet.dart';
import 'goals_controller.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final goalsAsync = ref.watch(goalsControllerProvider);
    // Lifted here to avoid calling ref.watch inside a ListView itemBuilder,
    // which would trigger a rebuild during layout and cause assertion errors.
    final isPrivate = ref.watch(privacyProvider);
    final surplus = ref.watch(remainingProvider);
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.goalsTitle),
        centerTitle: true,
      ),
      floatingActionButton: AnimatedPressCard(
        child: FloatingActionButton.extended(
          onPressed: () {
            final ok = canAddGoal(
              premium: ref.read(premiumUnlockedProvider),
              currentCount:
                  ref.read(goalsControllerProvider).asData?.value.length ?? 0,
            );
            if (ensurePremiumAccess(context, allowed: ok)) {
              showGoalFormSheet(context);
            }
          },
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.goalsNewGoal),
        ),
      ),
      body: AsyncValueView(
        value: goalsAsync,
        onRetry: () => ref.invalidate(goalsControllerProvider),
        loading: const ListSkeleton(),
        data: (goals) {
          if (goals.isEmpty) {
            return EmptyView(
              icon: Icons.savings_outlined,
              message: l10n.goalsEmpty,
              action: FilledButton.icon(
                onPressed: () {
            final ok = canAddGoal(
              premium: ref.read(premiumUnlockedProvider),
              currentCount:
                  ref.read(goalsControllerProvider).asData?.value.length ?? 0,
            );
            if (ensurePremiumAccess(context, allowed: ok)) {
              showGoalFormSheet(context);
            }
          },
                icon: const Icon(Icons.add_rounded),
                label: Text(l10n.goalsNewGoal),
              ),
            );
          }
          // A sobra do mês é dividida entre as metas ainda não concluídas, para
          // que a previsão de meses de cada card seja coletivamente coerente
          // (cada meta recebe uma fatia da sobra, não a sobra inteira).
          final pending = goals.where((g) => !g.achieved).length;
          final surplusPerGoal = pending > 0 ? surplus / pending : 0.0;
          // Pending goals first (achieved ones sink to the bottom), and within
          // pending the closest to completion on top — the most motivating order.
          final ordered = [...goals]..sort((a, b) {
            if (a.achieved != b.achieved) return a.achieved ? 1 : -1;
            return b.progress.compareTo(a.progress);
          });
          return Column(
            children: [
              const _EmergencyBanner(),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md, AppSpacing.md, AppSpacing.md, 96),
                  itemCount: ordered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.md),
                  itemBuilder: (context, i) => StaggeredItem(
                    index: i,
                    child: _GoalCard(
                      goal: ordered[i],
                      isPrivate: isPrivate,
                      surplusShare: surplusPerGoal,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({
    required this.goal,
    required this.isPrivate,
    required this.surplusShare,
  });

  final SavingsGoal goal;
  final bool isPrivate;

  /// Fatia da sobra mensal atribuída a esta meta (sobra ÷ metas pendentes).
  final double surplusShare;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final progress = goal.progress.clamp(0.0, 1.0).toDouble();

    final monthsNeeded = (surplusShare > 0 && goal.remaining > 0)
        ? (goal.remaining / surplusShare).ceil()
        : null;

    return AnimatedPressCard(
      onTap: () => showGoalFormSheet(context, existing: goal),
      borderRadius: BorderRadius.circular(AppRadii.xl),
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AnimatedContainer(
                    duration: AppMotion.base,
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: goal.achieved
                          ? AppColors.income.withValues(alpha: 0.18)
                          : scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(
                      goal.achieved
                          ? Icons.emoji_events_rounded
                          : Icons.track_changes_rounded,
                      color: goal.achieved ? AppColors.income : scheme.primary,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          goal.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          goal.achieved
                              ? l10n.goalsAchieved
                              // Trunca (floor) para nunca exibir "100%" enquanto
                              // a meta não foi de fato concluída (achieved).
                              : l10n.goalsProgressPercent((progress * 100).floor()),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: goal.achieved
                                ? AppColors.income
                                : scheme.onSurfaceVariant,
                            fontWeight: goal.achieved
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _GoalMenu(goal: goal),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: progress),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                builder: (context, val, _) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: val,
                    minHeight: 10,
                    backgroundColor: scheme.surfaceContainerHighest,
                    color: goal.achieved ? AppColors.income : scheme.primary,
                  ),
                ),
              ),
              // Deadline-based pace takes priority; otherwise the surplus forecast.
              if (!goal.achieved && goal.targetDate != null) ...[
                const SizedBox(height: AppSpacing.sm),
                _PaceChip(goal: goal, isPrivate: isPrivate),
              ] else if (!goal.achieved && monthsNeeded != null) ...[
                const SizedBox(height: AppSpacing.sm),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: scheme.primaryContainer.withValues(alpha: 0.4),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.insights_rounded,
                          size: 15, color: scheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          l10n.goalsForecast(monthsNeeded),
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      AnimatedSwitcher(
                        duration: AppMotion.base,
                        child: isPrivate
                            ? Text(
                                Formatters.masked(),
                                key: ValueKey('hidden_saved_${goal.id}'),
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : AnimatedNumber(
                                key: ValueKey('visible_saved_${goal.id}'),
                                value: goal.savedAmount,
                                formatter: Formatters.money,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                      Text(
                        l10n.goalsOfAmount(isPrivate
                            ? Formatters.masked()
                            : Formatters.money(goal.targetAmount)),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                  if (!goal.achieved)
                    Text(
                      l10n.goalsRemainingAmount(isPrivate
                          ? Formatters.masked()
                          : Formatters.money(goal.remaining)),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () => showDepositSheet(context, goal),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                  label: Text(l10n.goalsSaveAmount),
                  style: FilledButton.styleFrom(
                    // Override global theme Size.fromHeight(52) = Size(∞, 52),
                    // which crashes when button is NOT in a full-width context.
                    minimumSize: const Size(0, 44),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.sm),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Deadline pace for a goal with a target date: the month to hit it and the
/// suggested monthly deposit — or an overdue warning when the date has passed.
class _PaceChip extends StatelessWidget {
  const _PaceChip({required this.goal, required this.isPrivate});
  final SavingsGoal goal;
  final bool isPrivate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final date = goal.targetDate!;
    final now = DateTime.now();
    final overdue = date.isBefore(DateTime(now.year, now.month, now.day));
    final suggested = suggestedMonthlyDeposit(
        remaining: goal.remaining, target: date, now: now);
    final color = overdue ? AppColors.expense : scheme.primary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(overdue ? Icons.event_busy_rounded : Icons.event_available_rounded,
              size: 15, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              overdue
                  ? l10n.goalsPaceOverdue(isPrivate
                      ? Formatters.masked()
                      : Formatters.money(goal.remaining))
                  : l10n.goalsPaceForecast(
                      Formatters.monthYear(date),
                      isPrivate
                          ? Formatters.masked()
                          : Formatters.money(suggested)),
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reserve status banner shown above the goals list once a goal is designated
/// as the emergency reserve and there is spending history to base months on.
class _EmergencyBanner extends ConsumerWidget {
  const _EmergencyBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(emergencyStatusProvider);
    if (status == null || status.avgMonthly <= 0) {
      return const SizedBox.shrink();
    }
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isPrivate = ref.watch(privacyProvider);
    final months = status.monthsSaved.toStringAsFixed(1).replaceAll('.', ',');

    return Padding(
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.md, AppSpacing.md, 0),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.primaryContainer.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(AppRadii.lg),
          border: Border.all(color: scheme.primary.withValues(alpha: 0.25)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.shield_rounded, color: scheme.primary, size: 20),
                const SizedBox(width: AppSpacing.sm),
                Flexible(
                  child: Text(l10n.emergencyFundTitle,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                ),
                const SizedBox(width: 4),
                InfoHint(
                  title: l10n.infoEmergencyTitle,
                  message: l10n.infoEmergencyBody,
                  size: 16,
                ),
                const Spacer(),
                Text(l10n.emergencyFundMonths(months),
                    style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w800, color: scheme.primary)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: status.progress,
                minHeight: 8,
                backgroundColor: scheme.surfaceContainerHighest,
                color: scheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              l10n.emergencyFundRecommended(isPrivate
                  ? Formatters.masked()
                  : Formatters.money(status.recommended)),
              style: theme.textTheme.labelSmall
                  ?.copyWith(color: scheme.onSurfaceVariant),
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
    final l10n = AppLocalizations.of(context);
    final isReserve = ref.watch(emergencyGoalIdProvider) == goal.id;
    return PopupMenuButton<String>(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
      onSelected: (value) async {
        if (value == 'edit') {
          await showGoalFormSheet(context, existing: goal);
        } else if (value == 'reserve') {
          await ref
              .read(emergencyGoalIdProvider.notifier)
              .set(isReserve ? null : goal.id);
        } else if (value == 'delete') {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadii.xl),
              ),
              title: Text(l10n.goalsDeleteTitle),
              content: Text(l10n.goalsDeleteConfirm(goal.name)),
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
          if (ok != true) return;
          try {
            await ref.read(goalsControllerProvider.notifier).remove(goal.id);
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
              Text(l10n.goalsEdit),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'reserve',
          child: Row(
            children: [
              Icon(isReserve ? Icons.shield_rounded : Icons.shield_outlined,
                  size: 18),
              const SizedBox(width: 8),
              Text(isReserve
                  ? l10n.emergencyFundUnset
                  : l10n.emergencyFundSet),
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
