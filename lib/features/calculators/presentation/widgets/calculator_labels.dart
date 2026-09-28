// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Localized wording for the calculators' domain values. The domain stays free
// of text; every mapping is an exhaustive switch, so adding a unit or an error
// case fails to compile until it has a label.

/// The inline message for a field error.
String calculatorErrorText(AppLocalizations l10n, CalculatorError error) => switch (error) {
  InvalidNumber() => l10n.calcErrorInvalidNumber,
  NonPositiveValue() => l10n.calcErrorNonPositive,
  IncompatibleUnits() => l10n.calcErrorIncompatibleUnits,
};

/// The unit symbol ("g", "kg", "un"…).
String unitLabel(AppLocalizations l10n, MeasureUnit unit) => switch (unit) {
  MeasureUnit.gram => l10n.calcUnitGram,
  MeasureUnit.kilogram => l10n.calcUnitKilogram,
  MeasureUnit.milliliter => l10n.calcUnitMilliliter,
  MeasureUnit.liter => l10n.calcUnitLiter,
  MeasureUnit.unit => l10n.calcUnitCount,
};

/// "por kg", "por 100 ml"…
String referenceLabel(AppLocalizations l10n, ReferenceQuantity reference) => switch (reference) {
  ReferenceQuantity.per100g => l10n.calcPer100g,
  ReferenceQuantity.perKg => l10n.calcPerKg,
  ReferenceQuantity.per100ml => l10n.calcPer100ml,
  ReferenceQuantity.perLiter => l10n.calcPerLiter,
  ReferenceQuantity.perUnit => l10n.calcPerUnit,
};

/// "Peso", "Volume", "Unidade".
String dimensionLabel(AppLocalizations l10n, MeasureDimension dimension) => switch (dimension) {
  MeasureDimension.mass => l10n.calcDimensionMass,
  MeasureDimension.volume => l10n.calcDimensionVolume,
  MeasureDimension.count => l10n.calcDimensionCount,
};

/// A pack size as typed-back to the user ("1.500 g", "1,5 L") — showing the
/// interpreted number exposes parser surprises like "1.500" meaning 1500.
String quantityLabel(AppLocalizations l10n, double quantity, MeasureUnit unit) =>
    '${Formatters.decimal(quantity)} ${unitLabel(l10n, unit)}';
