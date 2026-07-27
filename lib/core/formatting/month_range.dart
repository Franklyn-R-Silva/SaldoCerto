// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';

/// An inclusive-start, exclusive-end date range for a calendar month.
class MonthRange {
  MonthRange(DateTime anchor)
    : start = DateTime(anchor.year, anchor.month, 1),
      end = DateTime(anchor.year, anchor.month + 1, 1),
      month = DateTime(anchor.year, anchor.month, 1);

  final DateTime start; // first day 00:00
  final DateTime end; // first day of next month 00:00
  final DateTime month; // normalized first-of-month for display

  String get startIso => Formatters.isoDate(start);
  String get endIso => Formatters.isoDate(end);
}
