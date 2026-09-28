/// A vehicle's real mileage on each fuel, used instead of the 70% rule of
/// thumb when the driver knows it.
class VehicleEfficiency {
  const VehicleEfficiency({required this.ethanolKmPerLiter, required this.gasolineKmPerLiter});

  final double ethanolKmPerLiter;
  final double gasolineKmPerLiter;

  @override
  bool operator ==(Object other) =>
      other is VehicleEfficiency &&
      other.ethanolKmPerLiter == ethanolKmPerLiter &&
      other.gasolineKmPerLiter == gasolineKmPerLiter;

  @override
  int get hashCode => Object.hash(ethanolKmPerLiter, gasolineKmPerLiter);
}

/// The ethanol-vs-gasoline verdict. [either] when the difference per km is too
/// small to matter (inside the indifference band).
enum FuelChoice { ethanol, gasoline, either }

/// The outcome of comparing ethanol with gasoline at the pump.
class EthanolGasolineResult {
  const EthanolGasolineResult({
    required this.ethanolPrice,
    required this.gasolinePrice,
    required this.choice,
    required this.priceRatio,
    required this.parityThreshold,
    required this.usesCustomEfficiency,
    required this.savingsFraction,
    this.ethanolCostPerKm,
    this.gasolineCostPerKm,
    this.efficiencyLooksSwapped = false,
  });

  final double ethanolPrice;
  final double gasolinePrice;
  final FuelChoice choice;

  /// Ethanol price as a fraction of gasoline's (0.64 → "64%").
  final double priceRatio;

  /// The ratio below which ethanol pays off: 0.70 by the rule of thumb, or
  /// ethanol km/l ÷ gasoline km/l with the vehicle's real mileage.
  final double parityThreshold;

  final bool usesCustomEfficiency;

  /// How much cheaper per km the better fuel is, as a fraction of the pricier
  /// one (estimated through [parityThreshold] in the standard mode).
  final double savingsFraction;

  /// Cost to drive 1 km on each fuel — only known with real mileage.
  final double? ethanolCostPerKm;
  final double? gasolineCostPerKm;

  /// Ethanol mileage ≥ gasoline mileage is physically unusual (ethanol has
  /// less energy per liter) — most likely the two fields were swapped. A soft
  /// warning for the UI, never an error: the math is still valid.
  final bool efficiencyLooksSwapped;

  /// The fuel to pump when a single answer is needed (e.g. logging the
  /// expense): the lower cost per km, even inside the indifference band.
  FuelChoice get leaningChoice =>
      ethanolPrice / parityThreshold <= gasolinePrice ? FuelChoice.ethanol : FuelChoice.gasoline;

  @override
  String toString() => 'EthanolGasolineResult($choice, ratio=$priceRatio, threshold=$parityThreshold)';
}

/// Which gasoline grade is cheaper per liter.
enum GradeChoice { regular, premium, tie }

/// The outcome of comparing regular with premium (aditivada) gasoline.
class FuelGradeResult {
  const FuelGradeResult({
    required this.regularPrice,
    required this.premiumPrice,
    required this.cheaper,
    required this.diffPerLiter,
    required this.diffFraction,
    this.tankLiters,
    this.fullTankRegular,
    this.fullTankPremium,
    this.extraToFillTank,
  });

  final double regularPrice;
  final double premiumPrice;
  final GradeChoice cheaper;

  /// Absolute price gap per liter.
  final double diffPerLiter;

  /// [diffPerLiter] as a fraction of the cheaper grade's price.
  final double diffFraction;

  /// Tank size the projections below use; null when not informed.
  final double? tankLiters;
  final double? fullTankRegular;
  final double? fullTankPremium;

  /// Absolute cost gap to fill the whole tank ([diffPerLiter] × [tankLiters]).
  final double? extraToFillTank;

  @override
  String toString() => 'FuelGradeResult($cheaper, diff=$diffPerLiter/L, tank=$tankLiters)';
}
