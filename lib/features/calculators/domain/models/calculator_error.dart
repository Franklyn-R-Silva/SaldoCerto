// Project imports:
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';

/// Every input field across the calculators — errors point at one of these so
/// the UI can put the message under the exact field the user must fix.
enum CalcField {
  priceA,
  quantityA,
  priceB,
  quantityB,
  ethanolPrice,
  gasolinePrice,
  ethanolKmPerLiter,
  gasolineKmPerLiter,
  regularPrice,
  premiumPrice,
  tankLiters,
}

/// Why a calculator refused to compute. Sealed so the presentation layer maps
/// each case to a localized message with an exhaustive `switch`.
sealed class CalculatorError {
  const CalculatorError();

  /// The field to highlight, or null when the error isn't tied to one field.
  CalcField? get field;
}

/// The text didn't parse to a usable number (garbage, NaN or infinity).
final class InvalidNumber extends CalculatorError {
  const InvalidNumber(this.field);

  @override
  final CalcField field;

  @override
  bool operator ==(Object other) => other is InvalidNumber && other.field == field;

  @override
  int get hashCode => Object.hash(InvalidNumber, field);

  @override
  String toString() => 'InvalidNumber($field)';
}

/// A price, quantity, mileage or tank size that is zero or negative.
final class NonPositiveValue extends CalculatorError {
  const NonPositiveValue(this.field);

  @override
  final CalcField field;

  @override
  bool operator ==(Object other) => other is NonPositiveValue && other.field == field;

  @override
  int get hashCode => Object.hash(NonPositiveValue, field);

  @override
  String toString() => 'NonPositiveValue($field)';
}

/// Two offers measured in different dimensions (e.g. kg vs L) can't be
/// compared by unit price. The UI prevents this by construction (one dimension
/// selector for both products); the domain still guards it.
final class IncompatibleUnits extends CalculatorError {
  const IncompatibleUnits(this.a, this.b);

  final MeasureUnit a;
  final MeasureUnit b;

  @override
  CalcField? get field => null;

  @override
  bool operator ==(Object other) => other is IncompatibleUnits && other.a == a && other.b == b;

  @override
  int get hashCode => Object.hash(IncompatibleUnits, a, b);

  @override
  String toString() => 'IncompatibleUnits($a, $b)';
}

/// The shared input rule of every calculator: a finite number above zero.
/// Returns the error for [field], or null when [value] is usable.
CalculatorError? validatePositive(double value, CalcField field) {
  if (!value.isFinite) return InvalidNumber(field);
  if (value <= 0) return NonPositiveValue(field);
  return null;
}
