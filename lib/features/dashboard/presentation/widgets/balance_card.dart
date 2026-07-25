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

/// The hero card: how much is left this month, with a breakdown of income,
/// fixed bills and variable spending. Tapping the edit icon changes the salary.
/// Includes privacy mode toggle to hide sensitive balances.
class BalanceCard extends ConsumerWidget {
  const BalanceCard({
    super.key,
    required this.remaining,
    required this.income,
    required this.fixedBills,
    required this.spent,
    this.onEditSalary,
  });

  final double remaining;
  final double income;
  final double fixedBills;
  final double spent;
  final VoidCallback? onEditSalary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final positive = remaining >= 0;
    final onContainer = scheme.onPrimaryContainer;
    final isPrivate = ref.watch(privacyProvider);
    final privacyController = ref.read(privacyProvider.notifier);

    return AnimatedPressCard(
      onTap: onEditSalary,
      borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xl)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: const BorderRadius.all(Radius.circular(AppRadii.xl)),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scheme.primaryContainer,
              Color.lerp(scheme.primaryContainer, scheme.surface, 0.15)!,
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: scheme.primary.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: onContainer.withValues(alpha: 0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        positive
                            ? Icons.account_balance_wallet
                            : Icons.warning_amber_rounded,
                        size: 16,
                        color: positive ? onContainer : AppColors.expense,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Text(
                      l10n.dashboardBalanceTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: onContainer.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 4),
                    InfoHint(
                      title: l10n.infoBalanceTitle,
                      message: l10n.infoBalanceBody,
                      color: onContainer.withValues(alpha: 0.9),
                      size: 16,
                    ),
                  ],
                ),
                Row(
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: onContainer.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: IconButton(
                        onPressed: privacyController.toggle,
                        tooltip: isPrivate
                            ? l10n.dashboardShowValues
                            : l10n.dashboardHideValues,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          isPrivate
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: onContainer,
                          size: 18,
                        ),
                      ),
                    ),
                    if (onEditSalary != null) ...[
                      const SizedBox(width: 8),
                      Container(
                        decoration: BoxDecoration(
                          color: onContainer.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: IconButton(
                          onPressed: onEditSalary,
                          tooltip: l10n.dashboardEditIncome,
                          visualDensity: VisualDensity.compact,
                          icon: Icon(Icons.edit_outlined,
                              color: onContainer, size: 18),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // Scale the hero figure down (never up) so a large balance on a
            // narrow phone can't overflow the card; left-aligned so it still
            // reads as a number, not a centered banner.
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: AnimatedSwitcher(
                duration: AppMotion.slow,
                child: isPrivate
                    ? Text(
                        Formatters.masked(),
                        key: const ValueKey('hidden_balance'),
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: positive ? onContainer : AppColors.expense,
                        ),
                      )
                    : AnimatedNumber(
                        key: const ValueKey('visible_balance'),
                        value: remaining,
                        formatter: Formatters.money,
                        style: theme.textTheme.displaySmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.5,
                          color: positive ? onContainer : AppColors.expense,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Container(
              height: 1,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    onContainer.withValues(alpha: 0.02),
                    onContainer.withValues(alpha: 0.2),
                    onContainer.withValues(alpha: 0.02),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _BreakdownRow(
              icon: Icons.north_east_rounded,
              color: AppColors.income,
              label: l10n.dashboardIncomeLabel,
              value: income,
              sign: '+',
              onContainer: onContainer,
              isPrivate: isPrivate,
            ),
            const SizedBox(height: AppSpacing.md),
            _BreakdownRow(
              icon: Icons.event_repeat_rounded,
              color: AppColors.warning,
              label: l10n.dashboardFixedBills,
              value: fixedBills,
              sign: '−',
              onContainer: onContainer,
              isPrivate: isPrivate,
              infoTitle: l10n.infoFixedBillsTitle,
              infoMessage: l10n.infoFixedBillsBody,
            ),
            const SizedBox(height: AppSpacing.md),
            _BreakdownRow(
              icon: Icons.south_west_rounded,
              color: AppColors.expense,
              label: l10n.dashboardVariableExpensesLabel,
              value: spent,
              sign: '−',
              onContainer: onContainer,
              isPrivate: isPrivate,
            ),
          ],
        ),
      ),
    );
  }
}

class _BreakdownRow extends StatelessWidget {
  const _BreakdownRow({
    required this.icon,
    required this.color,
    required this.label,
    required this.value,
    required this.sign,
    required this.onContainer,
    required this.isPrivate,
    this.infoTitle,
    this.infoMessage,
  });

  final IconData icon;
  final Color color;
  final String label;
  final double value;
  final String sign;
  final Color onContainer;
  final bool isPrivate;

  /// Optional plain-language explainer shown as an (i) next to the label.
  final String? infoTitle;
  final String? infoMessage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: AppSpacing.md),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: onContainer.withValues(alpha: 0.85),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        if (infoTitle != null && infoMessage != null) ...[
          const SizedBox(width: 4),
          InfoHint(
            title: infoTitle!,
            message: infoMessage!,
            color: onContainer.withValues(alpha: 0.85),
            size: 15,
          ),
        ],
        const Spacer(),
        AnimatedSwitcher(
          duration: AppMotion.slow,
          child: isPrivate
              ? Text(
                  Formatters.masked(),
                  key: ValueKey('hidden_$label'),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: onContainer,
                  ),
                )
              : AnimatedNumber(
                  key: ValueKey('visible_$label'),
                  value: value,
                  formatter: (v) => '$sign ${Formatters.money(v)}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: onContainer,
                  ),
                ),
        ),
      ],
    );
  }
}
