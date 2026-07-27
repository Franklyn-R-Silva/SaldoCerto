// Flutter imports:
import 'package:flutter/material.dart';

/// One option of a [FormTypeSegment]: a value, its label and an optional icon.
@immutable
class FormSegment<T> {
  const FormSegment({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A thin wrapper over [SegmentedButton] for single-select form toggles (e.g.
/// expense vs income). Shared by the personal recurring form and the company
/// entry/recurring forms so the toggle looks and behaves identically across
/// modes; only the [segments] (and their value type [T]) differ per caller.
class FormTypeSegment<T> extends StatelessWidget {
  const FormTypeSegment({
    super.key,
    required this.segments,
    required this.selected,
    required this.onChanged,
  });

  final List<FormSegment<T>> segments;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<T>(
      segments: [
        for (final s in segments)
          ButtonSegment<T>(
            value: s.value,
            label: Text(s.label),
            icon: s.icon == null ? null : Icon(s.icon),
          ),
      ],
      selected: {selected},
      onSelectionChanged: (s) => onChanged(s.first),
    );
  }
}
