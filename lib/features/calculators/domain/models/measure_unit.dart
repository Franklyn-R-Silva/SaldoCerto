/// What a shelf quantity measures. Two offers are only comparable within the
/// same dimension — grams against liters has no meaningful unit price.
enum MeasureDimension { mass, volume, count }

/// A unit a product is sold in, normalized to its dimension's base unit
/// (gram, milliliter or piece) by [baseFactor].
enum MeasureUnit {
  gram(MeasureDimension.mass, 1),
  kilogram(MeasureDimension.mass, 1000),
  milliliter(MeasureDimension.volume, 1),
  liter(MeasureDimension.volume, 1000),
  unit(MeasureDimension.count, 1);

  const MeasureUnit(this.dimension, this.baseFactor);

  final MeasureDimension dimension;

  /// How many base units one of this unit holds (1 kg = 1000 g).
  final double baseFactor;

  /// The units offered for [dimension], smallest first — the first one is the
  /// default when the user switches dimension.
  static List<MeasureUnit> of(MeasureDimension dimension) => [
    for (final u in values)
      if (u.dimension == dimension) u,
  ];
}

/// The quantity a unit price is expressed in ("R$ 12,00 por kg"). Display-only:
/// the savings percentage is the same whichever reference is shown.
enum ReferenceQuantity {
  per100g(MeasureDimension.mass, 100),
  perKg(MeasureDimension.mass, 1000),
  per100ml(MeasureDimension.volume, 100),
  perLiter(MeasureDimension.volume, 1000),
  perUnit(MeasureDimension.count, 1);

  const ReferenceQuantity(this.dimension, this.baseAmount);

  final MeasureDimension dimension;

  /// The reference size in base units (per kg → 1000 g).
  final double baseAmount;

  /// The reference that reads naturally for a comparison: per kg / per liter
  /// once the larger pack reaches 1 kg / 1 L (shelf labels use that scale),
  /// otherwise per 100 g / 100 ml so small packs don't show tiny numbers like
  /// "R$ 0,02 por g". Counted items are always compared per unit.
  static ReferenceQuantity forComparison(MeasureDimension dimension, double largestBaseQuantity) => switch (dimension) {
    MeasureDimension.count => perUnit,
    MeasureDimension.mass => largestBaseQuantity >= 1000 ? perKg : per100g,
    MeasureDimension.volume => largestBaseQuantity >= 1000 ? perLiter : per100ml,
  };
}
