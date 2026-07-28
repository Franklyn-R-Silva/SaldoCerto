// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/application/company_providers.dart';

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

  group('monthsElapsedFor', () {
    final now = DateTime(2026, 7, 15);

    test('a current-year month counts January through that month', () {
      expect(monthsElapsedFor(DateTime(2026, 3), now), 3);
      expect(monthsElapsedFor(DateTime(2026, 7), now), 7);
    });

    test('a not-yet-reached month this year is capped at the current month', () {
      // Viewing December while it is only July: real data spans 7 months, so the
      // denominator must not jump to 12.
      expect(monthsElapsedFor(DateTime(2026, 12), now), 7);
    });

    test('a prior year is complete → 12 months (no over-projection)', () {
      // Regression: viewing March 2025 used to divide a full year's revenue by 3
      // and ×12 (4× too high). A finished year projects to itself.
      expect(monthsElapsedFor(DateTime(2025, 3), now), 12);
      expect(monthsElapsedFor(DateTime(2025, 12), now), 12);
    });

    test('a future year has not started → clamp to 1 (revenue is 0 anyway)', () {
      expect(monthsElapsedFor(DateTime(2027, 1), now), 1);
    });
  });

  group('revenueWindowMonth', () {
    final now = DateTime(2026, 7, 15);

    test('a finished year reads through December, not the selected month', () {
      // Regressão: a receita vinha só de jan–mar/2025 enquanto o denominador
      // era 12, reportando o faturamento de um trimestre como o do ano.
      expect(revenueWindowMonth(DateTime(2025, 3), now), DateTime(2025, 12));
    });

    test('the current year keeps the selected month', () {
      expect(revenueWindowMonth(DateTime(2026, 3), now), DateTime(2026, 3));
      expect(revenueWindowMonth(DateTime(2026, 12), now), DateTime(2026, 12));
    });

    test('numerator and denominator span the same months', () {
      // A invariante que o bug quebrava: a janela lida tem exatamente tantos
      // meses quanto o divisor da projeção.
      for (final selected in [
        DateTime(2025, 3),
        DateTime(2025, 11),
        DateTime(2026, 3),
        DateTime(2026, 7),
      ]) {
        expect(
          revenueWindowMonth(selected, now).month,
          monthsElapsedFor(selected, now),
          reason: 'janela e divisor divergem para $selected',
        );
      }
    });
  });
}
