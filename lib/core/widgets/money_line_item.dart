// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import '../formatting/formatters.dart';

/// A label + right-aligned money amount row. Shared by the company home
/// cash-flow card and the managerial DRE: the amount is coloured and, when
/// [bold] is set, emphasised. The label expands to avoid overflow on long text.
class MoneyLineItem extends StatelessWidget {
  const MoneyLineItem({
    super.key,
    required this.label,
    required this.value,
    required this.color,
    this.bold = false,
  });

  final String label;
  final double value;
  final Color color;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weight = bold ? FontWeight.w700 : FontWeight.w500;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(
            Formatters.money(value),
            style: theme.textTheme.bodyLarge
                ?.copyWith(color: color, fontWeight: weight),
          ),
        ],
      ),
    );
  }
}
