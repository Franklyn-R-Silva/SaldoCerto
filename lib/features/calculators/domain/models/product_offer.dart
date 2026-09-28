// Project imports:
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';

/// One product on the shelf: what it costs and how much comes in the pack.
class ProductOffer {
  const ProductOffer({required this.price, required this.quantity, required this.unit});

  /// Shelf price of the whole pack.
  final double price;

  /// Pack size in [unit] (e.g. 500 for "500 g", 1,5 for "1,5 L").
  final double quantity;

  final MeasureUnit unit;

  /// Pack size in the dimension's base unit (grams, milliliters or pieces).
  double get baseQuantity => quantity * unit.baseFactor;

  @override
  bool operator ==(Object other) =>
      other is ProductOffer && other.price == price && other.quantity == quantity && other.unit == unit;

  @override
  int get hashCode => Object.hash(price, quantity, unit);

  @override
  String toString() => 'ProductOffer($price for $quantity ${unit.name})';
}
