/// Whole months from [now] until [target] (calendar months), floored at 1 so a
/// due-or-past deadline still suggests the full remaining amount this month.
int monthsUntil(DateTime target, DateTime now) {
  final months = (target.year - now.year) * 12 + (target.month - now.month);
  return months < 1 ? 1 : months;
}

/// Monthly deposit needed to reach a goal's [remaining] by [target], starting
/// from [now]. Zero when nothing is left. Pure so it can be unit-tested.
double suggestedMonthlyDeposit({
  required double remaining,
  required DateTime target,
  required DateTime now,
}) {
  if (remaining <= 0) return 0;
  return remaining / monthsUntil(target, now);
}
