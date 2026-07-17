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
import '../../../../core/widgets/info_hint.dart';
import '../dashboard_providers.dart';

/// "Saldo seguro hoje" — the opinionated answer to the one question the app is
/// repositioning around: *quanto ainda posso gastar hoje sem furar o mês?*
///
/// Renders nothing when [safeToSpendTodayProvider] is null (not the current
/// month, or no income yet). When the month is already in the red it says so
/// plainly — the "app that says no" — instead of hiding the bad news.
class SafeToSpendCard extends ConsumerWidget {
  const SafeToSpendCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(safeToSpendTodayProvider);
    if (data == null) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isPrivate = ref.watch(privacyProvider);

    final overBudget = data.overBudget;
    final spentOut = !overBudget && data.remainingToday <= 0;
    // Green while there's headroom today; amber once the day's allowance is
    // used up; red when the whole month is already over budget.
    final accent = overBudget
        ? AppColors.expense
        : (spentOut ? AppColors.warning : AppColors.income);

    final String message;
    if (overBudget) {
      message = l10n.dashboardSafeOverBudget;
    } else if (spentOut) {
      message = l10n.dashboardSafeSpentOut;
    } else {
      message = l10n.dashboardSafeBody;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xl)),
        border: Border.all(color: accent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.today_rounded, color: accent, size: 18),
              ),
              const SizedBox(width: AppSpacing.sm),
              Text(
                l10n.dashboardSafeTitle,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(width: 4),
              InfoHint(
                title: l10n.infoSafeTitle,
                message: l10n.infoSafeBody,
                color: scheme.onSurfaceVariant,
                size: 16,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: isPrivate
                ? Text(
                    Formatters.masked(),
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: accent,
                    ),
                  )
                : AnimatedNumber(
                    value: data.remainingToday,
                    formatter: Formatters.money,
                    style: theme.textTheme.displaySmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                      color: accent,
                    ),
                  ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}
