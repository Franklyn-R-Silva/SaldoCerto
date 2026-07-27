// Project imports:
import 'package:saldocerto/features/company/domain/models/company.dart';

/// A tax estimate for a regime (reference data, not per-company). Mirrors
/// `company_tax_rates` (migration 0035). It feeds the billing card's rough
/// reserve/DAS/ceiling — still an ESTIMATE, never an official calculation.
class CompanyTaxRate {
  const CompanyTaxRate({
    required this.regime,
    required this.label,
    required this.monthlyFixed,
    required this.rate,
    this.annualCeiling,
  });

  final TaxRegime regime;
  final String label;

  /// Fixed monthly tax in BRL (the MEI DAS); 0 when the regime is percentage-based.
  final double monthlyFixed;

  /// Estimated rate over revenue (the Simples slice); 0 for a fixed regime.
  final double rate;

  /// Yearly revenue ceiling for the regime, or null when not applicable.
  final double? annualCeiling;

  factory CompanyTaxRate.fromMap(Map<String, dynamic> map) {
    return CompanyTaxRate(
      regime: TaxRegime.fromName(map['regime'] as String?),
      label: (map['label'] as String?) ?? '',
      monthlyFixed: (map['monthly_fixed'] as num?)?.toDouble() ?? 0,
      rate: (map['rate'] as num?)?.toDouble() ?? 0,
      annualCeiling: (map['annual_ceiling'] as num?)?.toDouble(),
    );
  }
}

/// Built-in fallback estimates used when `company_tax_rates` has not been seeded
/// yet (or the table does not exist because 0035 was not applied). Keeps the
/// billing card working without the migration; the DB rows override these once
/// present. Values mirror what the code used before PR3 — plainly an estimate.
const Map<TaxRegime, CompanyTaxRate> kFallbackTaxRates = {
  TaxRegime.mei: CompanyTaxRate(
    regime: TaxRegime.mei,
    label: 'MEI — DAS fixo (estimativa)',
    monthlyFixed: 76.00,
    rate: 0,
    annualCeiling: 81000,
  ),
  TaxRegime.simples: CompanyTaxRate(
    regime: TaxRegime.simples,
    label: 'Simples Nacional (estimativa)',
    monthlyFixed: 0,
    rate: 0.06,
    annualCeiling: 4800000,
  ),
};

/// The rate to use for [regime]: a DB row when present, else the built-in
/// fallback, else null (regime `none` has no tax estimate).
CompanyTaxRate? taxRateFor(TaxRegime regime, Map<TaxRegime, CompanyTaxRate> rates) {
  return rates[regime] ?? kFallbackTaxRates[regime];
}
