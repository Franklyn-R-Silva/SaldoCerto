/// An inclusive-start, exclusive-end date range for a calendar month.
class MonthRange {
  MonthRange(DateTime anchor)
      : start = DateTime(anchor.year, anchor.month, 1),
        end = DateTime(anchor.year, anchor.month + 1, 1),
        month = DateTime(anchor.year, anchor.month, 1);

  final DateTime start; // first day 00:00
  final DateTime end; // first day of next month 00:00
  final DateTime month; // normalized first-of-month for display

  String get startIso => _iso(start);
  String get endIso => _iso(end);

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
