// Flutter imports:
import 'package:flutter/material.dart';

/// A day-of-month (1–31) dropdown for recurring bills, shared by the personal
/// and company recurring forms. [optionLabel] formats each day option (defaults
/// to the plain number); [label] is the field's label.
class DueDayField extends StatelessWidget {
  const DueDayField({
    super.key,
    required this.value,
    required this.label,
    required this.onChanged,
    this.optionLabel,
  });

  final int value;
  final String label;
  final ValueChanged<int> onChanged;
  final String Function(int day)? optionLabel;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      initialValue: value,
      decoration: InputDecoration(labelText: label),
      items: [
        for (var d = 1; d <= 31; d++)
          DropdownMenuItem(
            value: d,
            child: Text(optionLabel?.call(d) ?? '$d'),
          ),
      ],
      onChanged: (v) => onChanged(v ?? value),
    );
  }
}
