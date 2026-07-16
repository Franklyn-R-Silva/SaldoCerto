// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/privacy/privacy_provider.dart';
import '../../../../core/widgets/info_hint.dart';
import '../dashboard_providers.dart';

/// Projects the month-end balance at the current spending pace. Renders nothing
/// unless the current month is selected and there is income (see
/// [monthForecastProvider]).
class MonthForecastCard extends ConsumerWidget {
  const MonthForecastCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final forecast = ref.watch(monthForecastProvider);
    if (forecast == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final isPrivate = ref.watch(privacyProvider);
    final negative = forecast.negative;
    final accent = negative ? AppColors.expense : AppColors.income;
    final amount = isPrivate
        ? Formatters.masked()
        : Formatters.money(forecast.projectedBalance.abs());
    final spend = isPrivate
        ? Formatters.masked()
        : Formatters.money(forecast.projectedSpend);

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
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
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.trending_up_rounded,
                        size: 16, color: accent),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Text(l10n.dashboardForecastTitle,
                      style: theme.textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  InfoHint(
                    title: l10n.infoForecastTitle,
                    message: l10n.infoForecastBody,
                    size: 15,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                amount,
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: accent,
                ),
              ),
              Text(
                negative
                    ? l10n.dashboardForecastShortfallLabel
                    : l10n.dashboardForecastLeftoverLabel,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 6),
              Text(
                l10n.dashboardForecastFooter(forecast.daysLeft, spend),
                style: theme.textTheme.labelSmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
