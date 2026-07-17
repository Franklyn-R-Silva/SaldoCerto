// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../budget/presentation/category_form_sheet.dart';
import '../../../goals/presentation/goal_form_sheet.dart';
import '../../../home/presentation/getting_started_provider.dart';
import '../../../recurring/presentation/recurring_form_sheet.dart';
import '../../../transactions/presentation/add_transaction_sheet.dart';

/// One activation step: whether it's done, its label, and the action that
/// completes it (opening the relevant creation sheet).
class _Step {
  const _Step({required this.done, required this.label, required this.onTap});
  final bool done;
  final String label;
  final VoidCallback onTap;
}

/// The "Primeiros passos" activation checklist, shown on the Dashboard for users
/// who haven't finished the four onboarding steps yet. Each pending row opens the
/// sheet that completes it; the card retires itself once all steps are done or
/// the user dismisses it (per-account, so it never leaks to another account).
class GettingStartedCard extends ConsumerWidget {
  const GettingStartedCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(gettingStartedProvider);
    final dismissed = ref.watch(gettingStartedDismissedProvider);

    // Hide until data has loaded (state != null), once everything is done, and
    // once dismissed. `dismissed == false` means loaded-and-not-dismissed (null
    // = still loading → stay hidden to avoid a flash).
    if (state == null || state.allDone || dismissed != false) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final steps = [
      _Step(
        done: state.hasTransaction,
        label: l10n.gettingStartedTxTitle,
        onTap: () => showAddTransactionSheet(context),
      ),
      _Step(
        done: state.hasBudget,
        label: l10n.gettingStartedBudgetTitle,
        onTap: () => showCategoryFormSheet(context),
      ),
      _Step(
        done: state.hasRecurring,
        label: l10n.gettingStartedRecurringTitle,
        onTap: () => showRecurringFormSheet(context),
      ),
      _Step(
        done: state.hasGoal,
        label: l10n.gettingStartedGoalTitle,
        onTap: () => showGoalFormSheet(context),
      ),
    ];

    return Container(
      // Own bottom margin so the surrounding list needs no extra spacer — when
      // the card hides (shrink) no gap is left behind.
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.sm, AppSpacing.sm, AppSpacing.sm),
      decoration: BoxDecoration(
        color: scheme.primary.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: rocket + title + progress + dismiss.
          Row(
            children: [
              Icon(Icons.rocket_launch_rounded, color: scheme.primary, size: 20),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  l10n.gettingStartedTitle,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                l10n.gettingStartedProgress(state.done, GettingStartedState.total),
                style: theme.textTheme.labelMedium?.copyWith(
                    color: scheme.primary, fontWeight: FontWeight.w700),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: l10n.gettingStartedDismiss,
                icon: Icon(Icons.close_rounded,
                    size: 18, color: scheme.onSurfaceVariant),
                onPressed: () => ref
                    .read(gettingStartedDismissedProvider.notifier)
                    .dismiss(),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: state.done / GettingStartedState.total,
              minHeight: 6,
              backgroundColor: scheme.primary.withValues(alpha: 0.12),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          for (final step in steps) _StepRow(step: step, scheme: scheme),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.step, required this.scheme});

  final _Step step;
  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      child: Row(
        children: [
          Icon(
            step.done
                ? Icons.check_circle_rounded
                : Icons.radio_button_unchecked_rounded,
            size: 20,
            color: step.done ? scheme.primary : scheme.onSurfaceVariant,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              step.label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: step.done ? scheme.onSurfaceVariant : scheme.onSurface,
                decoration: step.done ? TextDecoration.lineThrough : null,
                fontWeight: step.done ? FontWeight.w400 : FontWeight.w600,
              ),
            ),
          ),
          if (!step.done)
            Icon(Icons.chevron_right_rounded, color: scheme.primary),
        ],
      ),
    );

    // Done steps are static; pending steps open their creation sheet on tap.
    if (step.done) return row;
    return Semantics(
      button: true,
      label: step.label,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: step.onTap,
        child: row,
      ),
    );
  }
}
