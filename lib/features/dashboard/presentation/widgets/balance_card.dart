import 'package:flutter/material.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';

/// The hero card: how much is left this month, with income vs spent below.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.remaining,
    required this.income,
    required this.spent,
  });

  final double remaining;
  final double income;
  final double spent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final positive = remaining >= 0;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Saldo disponível',
                style: theme.textTheme.bodyMedium
                    ?.copyWith(color: scheme.onPrimaryContainer)),
            const SizedBox(height: AppSpacing.xs),
            Text(
              Formatters.money(remaining),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: positive ? scheme.onPrimaryContainer : AppColors.expense,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                Expanded(
                  child: _Metric(
                    label: 'Entradas',
                    value: income,
                    color: AppColors.income,
                    icon: Icons.north_east,
                  ),
                ),
                Expanded(
                  child: _Metric(
                    label: 'Gastos',
                    value: spent,
                    color: AppColors.expense,
                    icon: Icons.south_west,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: AppSpacing.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer)),
            Text(Formatters.money(value),
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700)),
          ],
        ),
      ],
    );
  }
}
