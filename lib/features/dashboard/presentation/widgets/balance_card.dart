// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../../../app/theme/app_theme.dart';
import '../../../../core/formatting/formatters.dart';

/// The hero card: how much is left this month, with a breakdown of income,
/// fixed bills and variable spending. Tapping the edit icon changes the salary.
class BalanceCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final positive = remaining >= 0;
    final onContainer = scheme.onPrimaryContainer;

    return Card(
      color: scheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Saldo disponível',
                    style: theme.textTheme.bodyMedium
                        ?.copyWith(color: onContainer)),
                if (onEditSalary != null)
                  IconButton(
                    onPressed: onEditSalary,
                    tooltip: 'Editar renda',
                    visualDensity: VisualDensity.compact,
                    icon: Icon(Icons.edit_outlined, color: onContainer, size: 20),
                  ),
              ],
            ),
            // Animated count-up when the balance changes.
            TweenAnimationBuilder<double>(
              tween: Tween<double>(begin: 0, end: remaining),
              duration: const Duration(milliseconds: 650),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => Text(
                Formatters.money(value),
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: positive ? onContainer : AppColors.expense,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Divider(color: onContainer.withValues(alpha: 0.2), height: 1),
            const SizedBox(height: AppSpacing.md),
            _BreakdownRow(
              icon: Icons.north_east,
              color: AppColors.income,
              label: 'Entradas',
              value: income,
              sign: '+',
              onContainer: onContainer,
            ),
            const SizedBox(height: AppSpacing.sm),
            _BreakdownRow(
              icon: Icons.event_repeat,
              color: AppColors.warning,
              label: 'Contas fixas',
              value: fixedBills,
              sign: '−',
              onContainer: onContainer,
            ),
            const SizedBox(height: AppSpacing.sm),
            _BreakdownRow(
              icon: Icons.south_west,
              color: AppColors.expense,
              label: 'Gastos',
              value: spent,
              sign: '−',
              onContainer: onContainer,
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
  });

  final IconData icon;
  final Color color;
  final String label;
  final double value;
  final String sign;
  final Color onContainer;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        CircleAvatar(
          radius: 15,
          backgroundColor: color.withValues(alpha: 0.18),
          child: Icon(icon, color: color, size: 16),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(label,
              style: theme.textTheme.bodyMedium?.copyWith(color: onContainer)),
        ),
        Text('$sign ${Formatters.money(value)}',
            style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700, color: onContainer)),
      ],
    );
  }
}
