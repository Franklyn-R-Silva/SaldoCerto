// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calc_outcome.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';
import 'package:saldocerto/features/calculators/domain/usecases/compare_ethanol_gasoline.dart';

const _compare = CompareEthanolGasoline();

EthanolGasolineResult _ok({required double ethanol, required double gasoline, VehicleEfficiency? efficiency}) =>
    switch (_compare(ethanolPrice: ethanol, gasolinePrice: gasoline, efficiency: efficiency)) {
      CalcOk(:final value) => value,
      CalcRejected(:final error) => throw StateError('unexpected rejection: $error'),
    };

CalculatorError _rejected({required double ethanol, required double gasoline, VehicleEfficiency? efficiency}) =>
    switch (_compare(ethanolPrice: ethanol, gasolinePrice: gasoline, efficiency: efficiency)) {
      CalcOk(:final value) => throw StateError('unexpected result: $value'),
      CalcRejected(:final error) => error,
    };

void main() {
  group('CompareEthanolGasoline — standard 70% rule', () {
    test('ethanol at 64% of gasoline → ethanol, 8,6% cheaper per km', () {
      final r = _ok(ethanol: 3.20, gasoline: 5.00);
      expect(r.choice, FuelChoice.ethanol);
      expect(r.priceRatio, closeTo(0.64, 1e-9));
      expect(r.parityThreshold, 0.70);
      expect(r.usesCustomEfficiency, isFalse);
      // 3,20 / 0,70 = 4,5714 per gasoline-equivalent liter vs 5,00.
      expect(r.savingsFraction, closeTo((5 - 3.2 / 0.7) / 5, 1e-9));
      expect(r.ethanolCostPerKm, isNull);
      expect(r.gasolineCostPerKm, isNull);
    });

    test('ethanol at 76% of gasoline → gasoline, 7,9% cheaper per km', () {
      final r = _ok(ethanol: 3.80, gasoline: 5.00);
      expect(r.choice, FuelChoice.gasoline);
      const equivalent = 3.8 / 0.7;
      expect(r.savingsFraction, closeTo((equivalent - 5) / equivalent, 1e-9));
    });

    test('ratio a hair under 70% is inside the indifference band → either', () {
      final r = _ok(ethanol: 3.49, gasoline: 5.00);
      expect(r.priceRatio, closeTo(0.698, 1e-9));
      expect(r.choice, FuelChoice.either);
    });

    test('ratio a hair over 70% is also "either", never a flip-flop verdict', () {
      expect(_ok(ethanol: 3.502, gasoline: 5.00).choice, FuelChoice.either);
    });

    test('the band is configurable', () {
      const strict = CompareEthanolGasoline(indifferenceBand: 0);
      final r = strict(ethanolPrice: 3.49, gasolinePrice: 5.00);
      expect(r, isA<CalcOk<EthanolGasolineResult>>());
      expect((r as CalcOk<EthanolGasolineResult>).value.choice, FuelChoice.ethanol);
    });
  });

  group('CompareEthanolGasoline — custom km/l', () {
    test('7 vs 10 km/l gives the same verdict as the 70% rule', () {
      const efficiency = VehicleEfficiency(ethanolKmPerLiter: 7, gasolineKmPerLiter: 10);
      final custom = _ok(ethanol: 3.20, gasoline: 5.00, efficiency: efficiency);
      final standard = _ok(ethanol: 3.20, gasoline: 5.00);
      expect(custom.choice, standard.choice);
      expect(custom.parityThreshold, closeTo(0.7, 1e-9));
      expect(custom.savingsFraction, closeTo(standard.savingsFraction, 1e-9));
      expect(custom.usesCustomEfficiency, isTrue);
    });

    test('real mileage moves the threshold and exposes cost per km', () {
      // 8 / 10 km/l → threshold 80%: ethanol at 76% now wins.
      const efficiency = VehicleEfficiency(ethanolKmPerLiter: 8, gasolineKmPerLiter: 10);
      final r = _ok(ethanol: 3.80, gasoline: 5.00, efficiency: efficiency);
      expect(r.parityThreshold, closeTo(0.8, 1e-9));
      expect(r.choice, FuelChoice.ethanol);
      expect(r.ethanolCostPerKm, closeTo(0.475, 1e-9));
      expect(r.gasolineCostPerKm, closeTo(0.5, 1e-9));
      expect(r.savingsFraction, closeTo(0.05, 1e-9));
      expect(r.efficiencyLooksSwapped, isFalse);
    });

    test('ethanol km/l ≥ gasoline km/l flags a soft warning, not an error', () {
      const efficiency = VehicleEfficiency(ethanolKmPerLiter: 12, gasolineKmPerLiter: 9);
      final r = _ok(ethanol: 3.80, gasoline: 5.00, efficiency: efficiency);
      expect(r.efficiencyLooksSwapped, isTrue);
      expect(r.choice, FuelChoice.ethanol);
    });
  });

  group('CompareEthanolGasoline — validation', () {
    test('non-positive prices are rejected on the right field', () {
      expect(_rejected(ethanol: 0, gasoline: 5), const NonPositiveValue(CalcField.ethanolPrice));
      expect(_rejected(ethanol: 3, gasoline: -1), const NonPositiveValue(CalcField.gasolinePrice));
    });

    test('non-positive or non-finite mileage is rejected', () {
      expect(
        _rejected(
          ethanol: 3,
          gasoline: 5,
          efficiency: const VehicleEfficiency(ethanolKmPerLiter: 0, gasolineKmPerLiter: 10),
        ),
        const NonPositiveValue(CalcField.ethanolKmPerLiter),
      );
      expect(
        _rejected(
          ethanol: 3,
          gasoline: 5,
          efficiency: const VehicleEfficiency(ethanolKmPerLiter: 7, gasolineKmPerLiter: double.infinity),
        ),
        const InvalidNumber(CalcField.gasolineKmPerLiter),
      );
    });
  });
}
