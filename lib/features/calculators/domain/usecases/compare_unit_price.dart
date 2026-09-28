// Dart imports:
import 'dart:math' as math;

// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calc_outcome.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/features/calculators/domain/models/product_offer.dart';
import 'package:saldocerto/features/calculators/domain/models/unit_price_comparison.dart';

/// Supermarket comparator: which of two packs is cheaper per gram, milliliter
/// or piece, and by how much.
///
/// Both prices are normalized to the dimension's base unit, so "R$ 5,50 for
/// 500 g" and "R$ 12,00 for 1 kg" compare directly. The savings is measured
/// against the pricier offer ("B is 8,3% cheaper"), which is how shoppers read
/// a discount.
final class CompareUnitPrice {
  const CompareUnitPrice();

  CalcOutcome<UnitPriceComparison> call(ProductOffer a, ProductOffer b) {
    final invalid =
        validatePositive(a.price, CalcField.priceA) ??
        validatePositive(a.quantity, CalcField.quantityA) ??
        validatePositive(b.price, CalcField.priceB) ??
        validatePositive(b.quantity, CalcField.quantityB);
    if (invalid != null) return CalcRejected(invalid);
    if (a.unit.dimension != b.unit.dimension) return CalcRejected(IncompatibleUnits(a.unit, b.unit));

    final unitA = a.price / a.baseQuantity;
    final unitB = b.price / b.baseQuantity;
    final expensive = math.max(unitA, unitB);
    final cheap = math.min(unitA, unitB);
    final fraction = (expensive - cheap) / expensive;

    // A tie is anything the UI would print as "0,0%": naming a winner next to
    // a zero percentage would contradict itself.
    final isTie = (fraction * 1000).round() == 0;
    final cheaper = isTie ? ComparedOption.tie : (unitA < unitB ? ComparedOption.a : ComparedOption.b);
    final cheaperBase = unitA < unitB ? a.baseQuantity : b.baseQuantity;

    final reference = ReferenceQuantity.forComparison(a.unit.dimension, math.max(a.baseQuantity, b.baseQuantity));
    return CalcOk(
      UnitPriceComparison(
        offerA: a,
        offerB: b,
        reference: reference,
        referencePriceA: unitA * reference.baseAmount,
        referencePriceB: unitB * reference.baseAmount,
        cheaper: cheaper,
        savingsFraction: fraction,
        savedAmount: isTie ? 0 : (expensive - cheap) * cheaperBase,
      ),
    );
  }
}
