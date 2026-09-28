// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/calculators/application/calculator_status.dart';
import 'package:saldocerto/features/calculators/application/calculators_providers.dart';
import 'package:saldocerto/features/calculators/domain/models/calculation_draft.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';
import 'package:saldocerto/features/calculators/domain/models/vehicle_profile.dart';

/// The two questions the fuel calculator answers.
enum FuelCalculatorMode { ethanolGasoline, fuelGrades }

/// Immutable view state of the fuel calculator: the raw text of every field of
/// both modes (switching mode keeps what was typed in the other) plus one
/// derived status per mode.
class FuelCalculatorState {
  const FuelCalculatorState({
    this.mode = FuelCalculatorMode.ethanolGasoline,
    this.ethanolPrice = '',
    this.gasolinePrice = '',
    this.useCustomEfficiency = false,
    this.ethanolKmPerLiter = '',
    this.gasolineKmPerLiter = '',
    this.regularPrice = '',
    this.premiumPrice = '',
    this.tankLiters = '',
    this.vehicleProfileApplied = false,
    this.ethanolStatus = const CalculatorIdle(),
    this.gradeStatus = const CalculatorIdle(),
  });

  final FuelCalculatorMode mode;
  final String ethanolPrice;
  final String gasolinePrice;

  /// Use the car's real km/l instead of the 70% rule.
  final bool useCustomEfficiency;
  final String ethanolKmPerLiter;
  final String gasolineKmPerLiter;
  final String regularPrice;
  final String premiumPrice;

  /// Shared by both modes: sizes the grade projection and the fill-up draft.
  final String tankLiters;

  /// Whether the saved vehicle profile was already used to pre-fill.
  final bool vehicleProfileApplied;

  final CalculatorStatus<EthanolGasolineResult> ethanolStatus;
  final CalculatorStatus<FuelGradeResult> gradeStatus;

  /// The error to show under [field] in the active mode.
  CalculatorError? errorFor(CalcField field) => switch (mode) {
    FuelCalculatorMode.ethanolGasoline => ethanolStatus.errorFor(field),
    FuelCalculatorMode.fuelGrades => gradeStatus.errorFor(field),
  };

  /// What the export buttons send for the active mode, once there is a result.
  FuelPurchaseDraft? get draft => switch (mode) {
    FuelCalculatorMode.ethanolGasoline => switch (ethanolStatus) {
      CalculatorReady(:final result) => FuelPurchaseDraft.fromEthanolGasoline(
        result,
        tankLiters: readField(tankLiters, CalcField.tankLiters).value,
      ),
      _ => null,
    },
    FuelCalculatorMode.fuelGrades => switch (gradeStatus) {
      CalculatorReady(:final result) => FuelPurchaseDraft.fromFuelGrades(result),
      _ => null,
    },
  };

  /// The car data worth remembering: each valid mileage/tank field, null for
  /// empty or unusable ones.
  VehicleProfile get vehicleProfile => VehicleProfile(
    ethanolKmPerLiter: readField(ethanolKmPerLiter, CalcField.ethanolKmPerLiter).value,
    gasolineKmPerLiter: readField(gasolineKmPerLiter, CalcField.gasolineKmPerLiter).value,
    tankLiters: readField(tankLiters, CalcField.tankLiters).value,
  );

  FuelCalculatorState copyWith({
    FuelCalculatorMode? mode,
    String? ethanolPrice,
    String? gasolinePrice,
    bool? useCustomEfficiency,
    String? ethanolKmPerLiter,
    String? gasolineKmPerLiter,
    String? regularPrice,
    String? premiumPrice,
    String? tankLiters,
    bool? vehicleProfileApplied,
    CalculatorStatus<EthanolGasolineResult>? ethanolStatus,
    CalculatorStatus<FuelGradeResult>? gradeStatus,
  }) => FuelCalculatorState(
    mode: mode ?? this.mode,
    ethanolPrice: ethanolPrice ?? this.ethanolPrice,
    gasolinePrice: gasolinePrice ?? this.gasolinePrice,
    useCustomEfficiency: useCustomEfficiency ?? this.useCustomEfficiency,
    ethanolKmPerLiter: ethanolKmPerLiter ?? this.ethanolKmPerLiter,
    gasolineKmPerLiter: gasolineKmPerLiter ?? this.gasolineKmPerLiter,
    regularPrice: regularPrice ?? this.regularPrice,
    premiumPrice: premiumPrice ?? this.premiumPrice,
    tankLiters: tankLiters ?? this.tankLiters,
    vehicleProfileApplied: vehicleProfileApplied ?? this.vehicleProfileApplied,
    ethanolStatus: ethanolStatus ?? this.ethanolStatus,
    gradeStatus: gradeStatus ?? this.gradeStatus,
  );
}

/// ViewModel of the fuel calculator (MVVM). Recomputes both comparisons
/// synchronously on every change through the injected use cases.
///
/// Deliberately does NOT watch the vehicle profile: every profile save would
/// rebuild this notifier and wipe what the user is typing. The tab pushes the
/// loaded profile in once via [applyVehicleProfile] instead.
class FuelCalculatorController extends Notifier<FuelCalculatorState> {
  @override
  FuelCalculatorState build() {
    ref.watch(authUserIdProvider); // CLAUDE.md § "Account isolation"
    return const FuelCalculatorState();
  }

  void setMode(FuelCalculatorMode mode) => _update(state.copyWith(mode: mode));
  void setEthanolPrice(String raw) => _update(state.copyWith(ethanolPrice: raw));
  void setGasolinePrice(String raw) => _update(state.copyWith(gasolinePrice: raw));
  void setUseCustomEfficiency(bool value) => _update(state.copyWith(useCustomEfficiency: value));
  void setEthanolKmPerLiter(String raw) => _update(state.copyWith(ethanolKmPerLiter: raw));
  void setGasolineKmPerLiter(String raw) => _update(state.copyWith(gasolineKmPerLiter: raw));
  void setRegularPrice(String raw) => _update(state.copyWith(regularPrice: raw));
  void setPremiumPrice(String raw) => _update(state.copyWith(premiumPrice: raw));
  void setTankLiters(String raw) => _update(state.copyWith(tankLiters: raw));

  /// Pre-fills from the saved [profile] — once, and only fields the user left
  /// empty, so a late load never overwrites typing. Known mileage for both
  /// fuels switches the custom (more precise) parity on.
  void applyVehicleProfile(VehicleProfile profile) {
    if (state.vehicleProfileApplied) return;
    String fill(String current, double? saved) =>
        current.trim().isEmpty && saved != null ? Formatters.decimal(saved) : current;
    _update(
      state.copyWith(
        ethanolKmPerLiter: fill(state.ethanolKmPerLiter, profile.ethanolKmPerLiter),
        gasolineKmPerLiter: fill(state.gasolineKmPerLiter, profile.gasolineKmPerLiter),
        tankLiters: fill(state.tankLiters, profile.tankLiters),
        useCustomEfficiency: state.useCustomEfficiency || profile.efficiency != null,
        vehicleProfileApplied: true,
      ),
    );
  }

  void _update(FuelCalculatorState next) =>
      state = next.copyWith(ethanolStatus: _evaluateEthanol(next), gradeStatus: _evaluateGrades(next));

  CalculatorStatus<EthanolGasolineResult> _evaluateEthanol(FuelCalculatorState s) {
    final ethanol = readField(s.ethanolPrice, CalcField.ethanolPrice);
    final gasoline = readField(s.gasolinePrice, CalcField.gasolinePrice);
    final ethanolKm = readField(s.ethanolKmPerLiter, CalcField.ethanolKmPerLiter);
    final gasolineKm = readField(s.gasolineKmPerLiter, CalcField.gasolineKmPerLiter);
    final custom = s.useCustomEfficiency;

    final error = firstError([ethanol, gasoline, if (custom) ethanolKm, if (custom) gasolineKm]);
    if (error != null) return CalculatorInvalid(error);

    final compare = ref.read(compareEthanolGasolineProvider);
    if (!custom) {
      if ((ethanol.value, gasoline.value) case (final e?, final g?)) {
        return statusFrom(compare(ethanolPrice: e, gasolinePrice: g));
      }
      return const CalculatorIdle();
    }
    if ((ethanol.value, gasoline.value, ethanolKm.value, gasolineKm.value) case (
      final e?,
      final g?,
      final ek?,
      final gk?,
    )) {
      return statusFrom(
        compare(
          ethanolPrice: e,
          gasolinePrice: g,
          efficiency: VehicleEfficiency(ethanolKmPerLiter: ek, gasolineKmPerLiter: gk),
        ),
      );
    }
    return const CalculatorIdle();
  }

  CalculatorStatus<FuelGradeResult> _evaluateGrades(FuelCalculatorState s) {
    final regular = readField(s.regularPrice, CalcField.regularPrice);
    final premium = readField(s.premiumPrice, CalcField.premiumPrice);
    final tank = readField(s.tankLiters, CalcField.tankLiters);

    final error = firstError([regular, premium, tank]);
    if (error != null) return CalculatorInvalid(error);

    if ((regular.value, premium.value) case (final r?, final p?)) {
      // The tank is optional: without it the per-liter comparison still stands.
      return statusFrom(ref.read(compareFuelGradesProvider)(regularPrice: r, premiumPrice: p, tankLiters: tank.value));
    }
    return const CalculatorIdle();
  }
}

final fuelCalculatorProvider = NotifierProvider.autoDispose<FuelCalculatorController, FuelCalculatorState>(
  FuelCalculatorController.new,
);
