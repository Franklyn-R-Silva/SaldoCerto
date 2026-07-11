// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';
import '../../../../core/privacy/privacy_provider.dart';
import '../../../../core/widgets/animations/animated_number.dart';
import '../../../../core/widgets/animations/animated_press_card.dart';
import '../../../../core/widgets/info_hint.dart';
import '../dashboard_providers.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// "Hoje" and "Esta semana" spending — only meaningful for the current month.
class PeriodSpendingCards extends ConsumerWidget {
  const PeriodSpendingCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(isCurrentMonthProvider)) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    final today = ref.watch(todaySpentProvider);
    final week = ref.watch(weekSpentProvider);
    return Row(
      children: [
        Expanded(
          child: _PeriodCard(
            label: l10n.dashboardSpentToday,
            value: today,
            icon: Icons.today_rounded,
            infoTitle: l10n.infoSpentTodayTitle,
            infoMessage: l10n.infoSpentTodayBody,
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: _PeriodCard(
            label: l10n.dashboardThisWeek,
            value: week,
            icon: Icons.date_range_rounded,
            infoTitle: l10n.infoSpentWeekTitle,
            infoMessage: l10n.infoSpentWeekBody,
          ),
        ),
      ],
    );
  }
}

class _PeriodCard extends ConsumerWidget {
  const _PeriodCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.infoTitle,
    required this.infoMessage,
  });

  final String label;
  final double value;
  final IconData icon;
  final String infoTitle;
  final String infoMessage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isPrivate = ref.watch(privacyProvider);

    return AnimatedPressCard(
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
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(icon, size: 16, color: theme.colorScheme.primary),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  InfoHint(title: infoTitle, message: infoMessage, size: 14),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: isPrivate
                    ? Text(
                        Formatters.masked(),
                        key: ValueKey('hidden_$label'),
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      )
                    : AnimatedNumber(
                        key: ValueKey('visible_$label'),
                        value: value,
                        formatter: Formatters.money,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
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
