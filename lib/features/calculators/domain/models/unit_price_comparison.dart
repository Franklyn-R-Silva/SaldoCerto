// Project imports:
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/features/calculators/domain/models/product_offer.dart';

/// Which of the two shelf offers is the better buy.
enum ComparedOption { a, b, tie }

/// The outcome of comparing two shelf offers by unit price.
class UnitPriceComparison {
  const UnitPriceComparison({
    required this.offerA,
    required this.offerB,
    required this.reference,
    required this.referencePriceA,
    required this.referencePriceB,
    required this.cheaper,
    required this.savingsFraction,
    required this.savedAmount,
  });

  final ProductOffer offerA;
  final ProductOffer offerB;

  /// The quantity both prices below are expressed in (per kg, per 100 ml…).
  final ReferenceQuantity reference;

  /// Price of A per [reference].
  final double referencePriceA;

  /// Price of B per [reference].
  final double referencePriceB;

  final ComparedOption cheaper;

  /// How much cheaper the better offer is, as a fraction of the pricier one's
  /// unit price (0.0833 → "8,3% mais barato"). Independent of [reference].
  final double savingsFraction;

  /// Money saved by buying the cheaper pack instead of paying the same amount
  /// of product at the pricier offer's unit price. 0 on a tie.
  final double savedAmount;

  /// The offer to buy, or null on a tie.
  ProductOffer? get cheaperOffer => switch (cheaper) {
    ComparedOption.a => offerA,
    ComparedOption.b => offerB,
    ComparedOption.tie => null,
  };

  @override
  String toString() =>
      'UnitPriceComparison($cheaper, ${reference.name}: A=$referencePriceA B=$referencePriceB, '
      'savings=$savingsFraction, saved=$savedAmount)';
}
