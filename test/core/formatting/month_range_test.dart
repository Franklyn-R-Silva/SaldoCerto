// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';

void main() {
  group('MonthRange', () {
    test('start is the first day, end is the first of the next month', () {
      final r = MonthRange(DateTime(2026, 7, 15));
      expect(r.start, DateTime(2026, 7, 1));
      expect(r.end, DateTime(2026, 8, 1));
      expect(r.month, DateTime(2026, 7, 1));
    });

    test('rolls over the year in December', () {
      final r = MonthRange(DateTime(2026, 12, 31));
      expect(r.start, DateTime(2026, 12, 1));
      expect(r.end, DateTime(2027, 1, 1));
    });

    test('iso strings are zero-padded yyyy-MM-dd', () {
      final r = MonthRange(DateTime(2026, 3, 9));
      expect(r.startIso, '2026-03-01');
      expect(r.endIso, '2026-04-01');
    });

    test('the range is inclusive-start, exclusive-end (half-open)', () {
      final r = MonthRange(DateTime(2026, 2, 1));
      // Feb 2026 has 28 days; the last instant belongs to the range, Mar 1 does not.
      expect(r.start.isBefore(DateTime(2026, 2, 28)), isTrue);
      expect(r.end, DateTime(2026, 3, 1));
    });
  });
}
