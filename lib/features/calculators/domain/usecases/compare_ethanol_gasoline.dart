// Dart imports:
import 'dart:math' as math;

// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calc_outcome.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';

/// Ethanol or gasoline? Ethanol yields fewer km per liter, so it only pays off
/// below a price parity: 70% of gasoline by the classic rule of thumb, or the
/// car's own ethanol ÷ gasoline mileage when [VehicleEfficiency] is given.
///
/// Both fuels are compared by cost per km. Ethanol's price is converted to a
/// "gasoline-equivalent liter" (price ÷ parity) so the standard and custom
/// modes share one formula — with 7 / 10 km/l the result equals the 70% rule.
final class CompareEthanolGasoline {
  const CompareEthanolGasoline({this.standardParity = 0.70, this.indifferenceBand = 0.01});

  /// Parity used when the vehicle's mileage is unknown.
  final double standardParity;

  /// Savings (as a fraction) under which the verdict is [FuelChoice.either]:
  /// at a 0,3% difference, "gasoline" vs "ethanol" would flip on a cent and the
  /// answer that matters to the driver is "doesn't matter".
  final double indifferenceBand;

  CalcOutcome<EthanolGasolineResult> call({
    required double ethanolPrice,
    required double gasolinePrice,
    VehicleEfficiency? efficiency,
  }) {
    final invalid =
        validatePositive(ethanolPrice, CalcField.ethanolPrice) ??
        validatePositive(gasolinePrice, CalcField.gasolinePrice) ??
        (efficiency == null
            ? null
            : validatePositive(efficiency.ethanolKmPerLiter, CalcField.ethanolKmPerLiter) ??
                  validatePositive(efficiency.gasolineKmPerLiter, CalcField.gasolineKmPerLiter));
    if (invalid != null) return CalcRejected(invalid);

    final threshold = efficiency == null
        ? standardParity
        : efficiency.ethanolKmPerLiter / efficiency.gasolineKmPerLiter;
    final ethanolEquivalent = ethanolPrice / threshold;
    final expensive = math.max(ethanolEquivalent, gasolinePrice);
    final fraction = (expensive - math.min(ethanolEquivalent, gasolinePrice)) / expensive;

    final FuelChoice choice;
    if (fraction < indifferenceBand) {
      choice = FuelChoice.either;
    } else {
      choice = ethanolEquivalent < gasolinePrice ? FuelChoice.ethanol : FuelChoice.gasoline;
    }

    return CalcOk(
      EthanolGasolineResult(
        ethanolPrice: ethanolPrice,
        gasolinePrice: gasolinePrice,
        choice: choice,
        priceRatio: ethanolPrice / gasolinePrice,
        parityThreshold: threshold,
        usesCustomEfficiency: efficiency != null,
        savingsFraction: fraction,
        ethanolCostPerKm: efficiency == null ? null : ethanolPrice / efficiency.ethanolKmPerLiter,
        gasolineCostPerKm: efficiency == null ? null : gasolinePrice / efficiency.gasolineKmPerLiter,
        efficiencyLooksSwapped: efficiency != null && efficiency.ethanolKmPerLiter >= efficiency.gasolineKmPerLiter,
      ),
    );
  }
}
