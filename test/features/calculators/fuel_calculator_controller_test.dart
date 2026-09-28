// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/calculators/application/calculator_status.dart';
import 'package:saldocerto/features/calculators/application/fuel_calculator_controller.dart';
import 'package:saldocerto/features/calculators/domain/models/calculation_draft.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';
import 'package:saldocerto/features/calculators/domain/models/vehicle_profile.dart';

ProviderContainer _container() {
  final c = ProviderContainer(overrides: [authUserIdProvider.overrideWithValue('user-a')]);
  addTearDown(c.dispose);
  // autoDispose: keep a listener, or the state resets between reads.
  c.listen(fuelCalculatorProvider, (_, _) {});
  return c;
}

T _ready<T>(CalculatorStatus<T> status) => switch (status) {
  CalculatorReady(:final result) => result,
  _ => throw StateError('expected a result, got $status'),
};

void main() {
  group('ethanol × gasoline', () {
    test('standard 70% rule → ethanol', () {
      final c = _container();
      c.read(fuelCalculatorProvider.notifier)
        ..setEthanolPrice('3,20')
        ..setGasolinePrice('5,00');
      final r = _ready(c.read(fuelCalculatorProvider).ethanolStatus);
      expect(r.choice, FuelChoice.ethanol);
      expect(r.usesCustomEfficiency, isFalse);
    });

    test('custom mileage on but not filled → idle; filled → custom verdict', () {
      final c = _container();
      final vm = c.read(fuelCalculatorProvider.notifier)
        ..setEthanolPrice('3,80')
        ..setGasolinePrice('5,00')
        ..setUseCustomEfficiency(true);
      expect(c.read(fuelCalculatorProvider).ethanolStatus, isA<CalculatorIdle<EthanolGasolineResult>>());

      vm
        ..setEthanolKmPerLiter('8')
        ..setGasolineKmPerLiter('10');
      final r = _ready(c.read(fuelCalculatorProvider).ethanolStatus);
      expect(r.usesCustomEfficiency, isTrue);
      expect(r.choice, FuelChoice.ethanol);
    });

    test('a bad km/l only matters while custom mileage is on', () {
      final c = _container();
      final vm = c.read(fuelCalculatorProvider.notifier)
        ..setEthanolPrice('3,20')
        ..setGasolinePrice('5,00')
        ..setEthanolKmPerLiter('x');
      expect(c.read(fuelCalculatorProvider).ethanolStatus, isA<CalculatorReady<EthanolGasolineResult>>());

      vm.setUseCustomEfficiency(true);
      final s = c.read(fuelCalculatorProvider);
      expect(s.errorFor(CalcField.ethanolKmPerLiter), const InvalidNumber(CalcField.ethanolKmPerLiter));
    });

    test('draft uses the tank size when known', () {
      final c = _container();
      c.read(fuelCalculatorProvider.notifier)
        ..setEthanolPrice('3,20')
        ..setGasolinePrice('5,00')
        ..setTankLiters('50');
      final draft = c.read(fuelCalculatorProvider).draft;
      expect(draft, isA<FuelPurchaseDraft>());
      expect((draft as FuelPurchaseDraft).fuel, FuelKind.ethanol);
      expect(draft.amount, closeTo(160, 1e-9));
    });
  });

  group('regular × premium', () {
    test('no tank → ready with tank projections null', () {
      final c = _container();
      c.read(fuelCalculatorProvider.notifier)
        ..setMode(FuelCalculatorMode.fuelGrades)
        ..setRegularPrice('5,89')
        ..setPremiumPrice('6,19');
      final r = _ready(c.read(fuelCalculatorProvider).gradeStatus);
      expect(r.cheaper, GradeChoice.regular);
      expect(r.extraToFillTank, isNull);
    });

    test('tank informed → extra cost and a draft with the savings', () {
      final c = _container();
      c.read(fuelCalculatorProvider.notifier)
        ..setMode(FuelCalculatorMode.fuelGrades)
        ..setRegularPrice('5,89')
        ..setPremiumPrice('6,19')
        ..setTankLiters('50');
      final s = c.read(fuelCalculatorProvider);
      expect(_ready(s.gradeStatus).extraToFillTank, closeTo(15, 1e-9));
      final draft = s.draft;
      expect(draft, isA<FuelPurchaseDraft>());
      expect((draft as FuelPurchaseDraft).fuel, FuelKind.regularGasoline);
      expect(draft.amount, closeTo(294.5, 1e-9));
      expect(draft.savedAmount, closeTo(15, 1e-9));
    });

    test('garbage tank → invalid on the tank field', () {
      final c = _container();
      c.read(fuelCalculatorProvider.notifier)
        ..setMode(FuelCalculatorMode.fuelGrades)
        ..setRegularPrice('5,89')
        ..setPremiumPrice('6,19')
        ..setTankLiters('5,0,0');
      expect(c.read(fuelCalculatorProvider).errorFor(CalcField.tankLiters), const InvalidNumber(CalcField.tankLiters));
    });

    test('switching mode keeps what was typed in the other one', () {
      final c = _container();
      c.read(fuelCalculatorProvider.notifier)
        ..setEthanolPrice('3,20')
        ..setMode(FuelCalculatorMode.fuelGrades)
        ..setMode(FuelCalculatorMode.ethanolGasoline);
      expect(c.read(fuelCalculatorProvider).ethanolPrice, '3,20');
    });
  });

  group('vehicle profile', () {
    test('pre-fills only empty fields, turns on custom mileage, and only once', () {
      final c = _container();
      final vm = c.read(fuelCalculatorProvider.notifier)..setTankLiters('40');

      vm.applyVehicleProfile(const VehicleProfile(ethanolKmPerLiter: 7.5, gasolineKmPerLiter: 10.8, tankLiters: 50));
      var s = c.read(fuelCalculatorProvider);
      expect(s.ethanolKmPerLiter, '7,5');
      expect(s.gasolineKmPerLiter, '10,8');
      expect(s.tankLiters, '40'); // the user's own value wins
      expect(s.useCustomEfficiency, isTrue);

      vm.applyVehicleProfile(const VehicleProfile(ethanolKmPerLiter: 1, gasolineKmPerLiter: 2));
      s = c.read(fuelCalculatorProvider);
      expect(s.ethanolKmPerLiter, '7,5');
    });

    test('vehicleProfile reflects the valid mileage/tank fields', () {
      final c = _container();
      c.read(fuelCalculatorProvider.notifier)
        ..setEthanolKmPerLiter('7,5')
        ..setGasolineKmPerLiter('0')
        ..setTankLiters('50');
      expect(
        c.read(fuelCalculatorProvider).vehicleProfile,
        const VehicleProfile(ethanolKmPerLiter: 7.5, tankLiters: 50),
      );
    });
  });
}
