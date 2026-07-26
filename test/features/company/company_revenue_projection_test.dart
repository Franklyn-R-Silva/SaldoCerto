// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/presentation/company_providers.dart';

void main() {
  group('projectAnnualRevenue', () {
    test('scales the run rate to a full year', () {
      // 21.000 booked over 7 months → 3.000/mês → 36.000/ano.
      final p = projectAnnualRevenue(21000, 7);
      expect(p.ytdRevenue, 21000);
      expect(p.monthsElapsed, 7);
      expect(p.projectedAnnual, closeTo(36000, 1e-9));
    });

    test('a single strong month does not extrapolate to 12x', () {
      // Same 10.000 total, but the year is already 5 months in: 24.000, not
      // 120.000 — the run-rate projection avoids the naive month x 12.
      final p = projectAnnualRevenue(10000, 5);
      expect(p.projectedAnnual, closeTo(24000, 1e-9));
    });

    test('January (month 1) projects that month x 12', () {
      final p = projectAnnualRevenue(5000, 1);
      expect(p.monthsElapsed, 1);
      expect(p.projectedAnnual, closeTo(60000, 1e-9));
    });

    test('December (month 12) equals the actual YTD total', () {
      final p = projectAnnualRevenue(90000, 12);
      expect(p.projectedAnnual, closeTo(90000, 1e-9));
    });

    test('zero or negative months elapsed is clamped to 1 (no divide-by-zero)',
        () {
      final p = projectAnnualRevenue(4000, 0);
      expect(p.monthsElapsed, 1);
      expect(p.projectedAnnual, closeTo(48000, 1e-9));
    });

    test('zero revenue projects zero', () {
      final p = projectAnnualRevenue(0, 6);
      expect(p.projectedAnnual, 0);
    });
  });
}
