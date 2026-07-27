// Flutter imports:
import 'package:flutter/material.dart';

/// A [ListTile] that opens a date picker on tap and reports the chosen date.
/// The [title] is caller-formatted (e.g. "Vence em 05/08/2026" or a prompt when
/// no date is set yet), so the same tile serves different labelling needs.
class DatePickerTile extends StatelessWidget {
  const DatePickerTile({
    super.key,
    required this.title,
    required this.initialDate,
    required this.onDatePicked,
    this.leading = const Icon(Icons.event_rounded),
    this.firstDate,
    this.lastDate,
    this.contentPadding = EdgeInsets.zero,
  });

  final String title;
  final DateTime initialDate;
  final ValueChanged<DateTime> onDatePicked;
  final Widget leading;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: contentPadding,
      leading: leading,
      title: Text(title),
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: initialDate,
          firstDate: firstDate ?? DateTime(2000),
          lastDate: lastDate ?? DateTime(2100),
        );
        if (picked != null) onDatePicked(picked);
      },
    );
  }
}
