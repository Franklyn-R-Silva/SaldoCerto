// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company.dart';
import 'package:saldocerto/features/company/domain/models/company_tax_rate.dart';

void main() {
  group('taxRateFor', () {
    test('uses the DB row when present (overrides the fallback)', () {
      const dbRow = CompanyTaxRate(
        regime: TaxRegime.simples,
        label: 'Anexo III',
        monthlyFixed: 0,
        rate: 0.045,
        annualCeiling: 5000000,
      );
      final r = taxRateFor(TaxRegime.simples, {TaxRegime.simples: dbRow});
      expect(r?.rate, 0.045);
      expect(r?.annualCeiling, 5000000);
    });

    test('falls back to the built-in estimate when the table is empty', () {
      final r = taxRateFor(TaxRegime.mei, const {});
      expect(r?.monthlyFixed, kFallbackTaxRates[TaxRegime.mei]?.monthlyFixed);
    });

    test('regime none has no tax estimate', () {
      expect(taxRateFor(TaxRegime.none, const {}), isNull);
    });

    test('fallback preserves the pre-PR3 numbers (MEI ceiling 81k, Simples 6%)',
        () {
      expect(kFallbackTaxRates[TaxRegime.mei]?.annualCeiling, 81000);
      expect(kFallbackTaxRates[TaxRegime.mei]?.rate, 0);
      expect(kFallbackTaxRates[TaxRegime.simples]?.rate, 0.06);
      expect(kFallbackTaxRates[TaxRegime.simples]?.monthlyFixed, 0);
    });
  });
}
