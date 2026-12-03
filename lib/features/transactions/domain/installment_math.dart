// Dart imports:
import 'dart:math';

/// The monthly effective interest rate of an installment plan: a [cashPrice]
/// (present value) repaid in [count] equal [parcel] payments — the Brazilian
/// "parcelado com juros" (installments with interest). Solves the annuity
/// (Tabela Price) equation
///
///   cashPrice = parcel · (1 − (1 + i)^−count) / i
///
/// for `i` by bisection. `i` is the effective rate per month (0.03 = 3%/month).
///
/// Returns 0 when there is no interest (the parcels sum to ≤ the cash price) and
/// null when the inputs can't describe a financing (non-positive values or
/// count < 1). The search brackets `i` in (0, 100%/month]; a plan whose rate would
/// exceed that ceiling returns null (the rate is unreliable — the caller shows
/// just the interest amount) instead of a misleading pinned "100,0%".
double? installmentMonthlyRate({
  required double cashPrice,
  required double parcel,
  required int count,
}) {
  if (cashPrice <= 0 || parcel <= 0 || count < 1) return null;
  if (parcel * count <= cashPrice) return 0; // no interest (or a discount)

  // Present value of the plan at monthly rate i. Strictly decreasing in i for
  // i > 0, so the equation has a single root we can bisect.
  double presentValueAt(double i) =>
      parcel * (1 - pow(1 + i, -count).toDouble()) / i;

  var low = 1e-9; // ~0%/month
  var high = 1.0; // 100%/month
  for (var k = 0; k < 100; k++) {
    final mid = (low + high) / 2;
    if (presentValueAt(mid) > cashPrice) {
      low = mid; // rate too low (present value too high) → raise it
    } else {
      high = mid;
    }
  }
  final rate = (low + high) / 2;
  // Saturated at the 100%/month bracket: the true rate is off the chart, so the
  // bisection can't pin it — don't report a bogus ~100%.
  return rate > 0.99 ? null : rate;
}

/// Total interest paid on an installment plan: `parcel · count − cashPrice`,
/// floored at 0 (a cash price above the financed total is a discount, not
/// negative interest).
double installmentInterest({
  required double cashPrice,
  required double parcel,
  required int count,
}) {
  final interest = parcel * count - cashPrice;
  return interest > 0 ? interest : 0;
}
