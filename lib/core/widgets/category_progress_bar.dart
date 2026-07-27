// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../../app/theme/app_theme.dart';

/// The spent-vs-limit progress bar for a budget/company category. Shared by the
/// personal budget list and the company categories list: it turns red when
/// [overBudget], and animates from empty on first paint unless [animate] is off.
class CategoryProgressBar extends StatelessWidget {
  const CategoryProgressBar({
    super.key,
    required this.progress,
    required this.color,
    required this.overBudget,
    this.animate = true,
    this.borderRadius = 6,
  });

  final double progress;
  final Color color;
  final bool overBudget;
  final bool animate;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final barColor = overBudget ? AppColors.expense : color;

    Widget bar(double value) => ClipRRect(
          borderRadius: BorderRadius.circular(borderRadius),
          child: LinearProgressIndicator(
            value: value,
            minHeight: 8,
            backgroundColor: scheme.surfaceContainerHighest,
            color: barColor,
          ),
        );

    if (!animate) return bar(progress);
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: progress),
      duration: const Duration(milliseconds: 650),
      curve: Curves.easeOutCubic,
      builder: (context, val, _) => bar(val),
    );
  }
}
