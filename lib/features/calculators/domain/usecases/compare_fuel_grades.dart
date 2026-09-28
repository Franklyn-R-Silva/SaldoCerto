// Dart imports:
import 'dart:math' as math;

// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calc_outcome.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';

/// Regular or premium (aditivada) gasoline: the price gap per liter and, when
/// the tank size is known, what that gap costs to fill the whole tank.
///
/// Values are absolute and paired with [GradeChoice], so a premium on sale
/// (cheaper than regular) reads the same way as the usual case instead of
/// leaving the UI to interpret negative numbers.
final class CompareFuelGrades {
  const CompareFuelGrades();

  CalcOutcome<FuelGradeResult> call({required double regularPrice, required double premiumPrice, double? tankLiters}) {
    final invalid =
        validatePositive(regularPrice, CalcField.regularPrice) ??
        validatePositive(premiumPrice, CalcField.premiumPrice) ??
        (tankLiters == null ? null : validatePositive(tankLiters, CalcField.tankLiters));
    if (invalid != null) return CalcRejected(invalid);

    final diff = (premiumPrice - regularPrice).abs();
    final fraction = diff / math.min(regularPrice, premiumPrice);
    // Same "prints as 0,0%" tie rule as the shelf comparator.
    final cheaper = (fraction * 1000).round() == 0
        ? GradeChoice.tie
        : (regularPrice < premiumPrice ? GradeChoice.regular : GradeChoice.premium);

    return CalcOk(
      FuelGradeResult(
        regularPrice: regularPrice,
        premiumPrice: premiumPrice,
        cheaper: cheaper,
        diffPerLiter: diff,
        diffFraction: fraction,
        tankLiters: tankLiters,
        fullTankRegular: tankLiters == null ? null : regularPrice * tankLiters,
        fullTankPremium: tankLiters == null ? null : premiumPrice * tankLiters,
        extraToFillTank: tankLiters == null ? null : diff * tankLiters,
      ),
    );
  }
}
