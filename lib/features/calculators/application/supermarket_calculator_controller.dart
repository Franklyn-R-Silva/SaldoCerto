// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/calculators/application/calculator_status.dart';
import 'package:saldocerto/features/calculators/application/calculators_providers.dart';
import 'package:saldocerto/features/calculators/domain/models/calculation_draft.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/features/calculators/domain/models/product_offer.dart';
import 'package:saldocerto/features/calculators/domain/models/unit_price_comparison.dart';

/// Immutable view state of the supermarket comparator. Keeps the raw text of
/// each field (the ViewModel is the source of truth, so the fields can be
/// refilled if their widgets are rebuilt) plus the derived [status].
class SupermarketCalculatorState {
  const SupermarketCalculatorState({
    this.dimension = MeasureDimension.mass,
    this.priceA = '',
    this.quantityA = '',
    this.unitA = MeasureUnit.gram,
    this.priceB = '',
    this.quantityB = '',
    this.unitB = MeasureUnit.gram,
    this.status = const CalculatorIdle(),
  });

  /// One dimension for both products: comparing kg with L is impossible by
  /// construction instead of an error the user has to read.
  final MeasureDimension dimension;
  final String priceA;
  final String quantityA;
  final MeasureUnit unitA;
  final String priceB;
  final String quantityB;
  final MeasureUnit unitB;
  final CalculatorStatus<UnitPriceComparison> status;

  /// What the export buttons send, once there is a result.
  ShelfPurchaseDraft? get draft => switch (status) {
    CalculatorReady(:final result) => ShelfPurchaseDraft.fromComparison(result),
    _ => null,
  };

  SupermarketCalculatorState copyWith({
    MeasureDimension? dimension,
    String? priceA,
    String? quantityA,
    MeasureUnit? unitA,
    String? priceB,
    String? quantityB,
    MeasureUnit? unitB,
    CalculatorStatus<UnitPriceComparison>? status,
  }) => SupermarketCalculatorState(
    dimension: dimension ?? this.dimension,
    priceA: priceA ?? this.priceA,
    quantityA: quantityA ?? this.quantityA,
    unitA: unitA ?? this.unitA,
    priceB: priceB ?? this.priceB,
    quantityB: quantityB ?? this.quantityB,
    unitB: unitB ?? this.unitB,
    status: status ?? this.status,
  );
}

/// ViewModel of the supermarket comparator (MVVM): the tab forwards every
/// keystroke here and renders [SupermarketCalculatorState]; this recomputes
/// the comparison synchronously through the [compareUnitPriceProvider] use case.
///
/// autoDispose: leaving the screen starts the next comparison from scratch.
/// Also re-keyed on the account, per CLAUDE.md § "Account isolation".
class SupermarketCalculatorController extends Notifier<SupermarketCalculatorState> {
  @override
  SupermarketCalculatorState build() {
    ref.watch(authUserIdProvider);
    return const SupermarketCalculatorState();
  }

  void setPriceA(String raw) => _update(state.copyWith(priceA: raw));
  void setQuantityA(String raw) => _update(state.copyWith(quantityA: raw));
  void setUnitA(MeasureUnit unit) => _update(state.copyWith(unitA: unit));
  void setPriceB(String raw) => _update(state.copyWith(priceB: raw));
  void setQuantityB(String raw) => _update(state.copyWith(quantityB: raw));
  void setUnitB(MeasureUnit unit) => _update(state.copyWith(unitB: unit));

  /// Switching Peso/Volume/Unidade moves both products to that dimension's
  /// smallest unit (g, ml, un) — the usual way packs are labeled.
  void setDimension(MeasureDimension dimension) {
    if (dimension == state.dimension) return;
    final unit = MeasureUnit.of(dimension).first;
    _update(state.copyWith(dimension: dimension, unitA: unit, unitB: unit));
  }

  void _update(SupermarketCalculatorState next) => state = next.copyWith(status: _evaluate(next));

  CalculatorStatus<UnitPriceComparison> _evaluate(SupermarketCalculatorState s) {
    final priceA = readField(s.priceA, CalcField.priceA);
    final quantityA = readField(s.quantityA, CalcField.quantityA);
    final priceB = readField(s.priceB, CalcField.priceB);
    final quantityB = readField(s.quantityB, CalcField.quantityB);

    final error = firstError([priceA, quantityA, priceB, quantityB]);
    if (error != null) return CalculatorInvalid(error);

    if ((priceA.value, quantityA.value, priceB.value, quantityB.value) case (
      final pa?,
      final qa?,
      final pb?,
      final qb?,
    )) {
      final compare = ref.read(compareUnitPriceProvider);
      return statusFrom(
        compare(
          ProductOffer(price: pa, quantity: qa, unit: s.unitA),
          ProductOffer(price: pb, quantity: qb, unit: s.unitB),
        ),
      );
    }
    return const CalculatorIdle();
  }
}

final supermarketCalculatorProvider =
    NotifierProvider.autoDispose<SupermarketCalculatorController, SupermarketCalculatorState>(
      SupermarketCalculatorController.new,
    );
