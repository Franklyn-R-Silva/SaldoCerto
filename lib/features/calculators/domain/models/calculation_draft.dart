// Project imports:
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';
import 'package:saldocerto/features/calculators/domain/models/product_offer.dart';
import 'package:saldocerto/features/calculators/domain/models/unit_price_comparison.dart';

/// A calculator result packaged for another feature (an expense, a shopping
/// list item…) through a `CalculationExportPort`.
///
/// Pure data: no wording. Each export adapter builds its own localized text
/// from the typed fields, with an exhaustive `switch` over the subclasses.
sealed class CalculationDraft {
  const CalculationDraft();

  /// What the user is about to pay for the chosen option — never the savings.
  /// 0 when unknown (e.g. fuel without a tank size), which export targets treat
  /// as "let the user type it".
  double get amount;

  /// Money the choice saves against the alternative, or null when it can't be
  /// expressed in money (a tie, or ethanol vs gasoline over different km).
  double? get savedAmount;
}

/// Buying the better shelf offer.
final class ShelfPurchaseDraft extends CalculationDraft {
  const ShelfPurchaseDraft({required this.option, required this.offer, this.savedAmount});

  /// The better offer; on a tie, offer A (both cost the same per unit).
  factory ShelfPurchaseDraft.fromComparison(UnitPriceComparison c) => ShelfPurchaseDraft(
    option: c.cheaper,
    offer: c.cheaperOffer ?? c.offerA,
    savedAmount: c.cheaper == ComparedOption.tie ? null : c.savedAmount,
  );

  final ComparedOption option;
  final ProductOffer offer;

  @override
  final double? savedAmount;

  @override
  double get amount => offer.price;
}

/// The fuel a draft is about.
enum FuelKind { ethanol, gasoline, regularGasoline, premiumGasoline }

/// Filling up with the chosen fuel.
final class FuelPurchaseDraft extends CalculationDraft {
  const FuelPurchaseDraft({required this.fuel, required this.pricePerLiter, this.liters, this.savedAmount});

  /// The cheaper fuel per km; [tankLiters] (when known) sizes the fill-up.
  factory FuelPurchaseDraft.fromEthanolGasoline(EthanolGasolineResult r, {double? tankLiters}) {
    final ethanol = r.leaningChoice == FuelChoice.ethanol;
    return FuelPurchaseDraft(
      fuel: ethanol ? FuelKind.ethanol : FuelKind.gasoline,
      pricePerLiter: ethanol ? r.ethanolPrice : r.gasolinePrice,
      liters: tankLiters,
    );
  }

  /// The cheaper grade; the savings is the tank-fill gap when the tank is known.
  factory FuelPurchaseDraft.fromFuelGrades(FuelGradeResult r) {
    final premium = r.cheaper == GradeChoice.premium;
    return FuelPurchaseDraft(
      fuel: premium ? FuelKind.premiumGasoline : FuelKind.regularGasoline,
      pricePerLiter: premium ? r.premiumPrice : r.regularPrice,
      liters: r.tankLiters,
      savedAmount: r.cheaper == GradeChoice.tie ? null : r.extraToFillTank,
    );
  }

  final FuelKind fuel;
  final double pricePerLiter;

  /// Liters to pump, or null when the tank size is unknown.
  final double? liters;

  @override
  final double? savedAmount;

  @override
  double get amount {
    final l = liters;
    return l == null ? 0 : pricePerLiter * l;
  }
}
