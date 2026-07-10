/// The month a purchase counts toward for the balance and the monthly budget.
///
/// For a credit-card purchase this is the month the card's invoice **closes**:
/// the first [closingDay] on or after the purchase date. A purchase made after
/// the card already closed therefore counts on the *next* invoice's month. The
/// result is normalized to the first of that month.
///
/// For everything else (no card, or a card without a closing day set)
/// competence equals the purchase date [occurredOn] unchanged.
DateTime competenceFor(DateTime occurredOn, int? closingDay) {
  if (closingDay == null) return occurredOn;
  final d = DateTime(occurredOn.year, occurredOn.month, occurredOn.day);
  // Clamp the closing day to the month length (a card that closes on the 31st
  // closes on the 28th/30th in shorter months).
  final lastDay = DateTime(d.year, d.month + 1, 0).day;
  final close =
      DateTime(d.year, d.month, closingDay > lastDay ? lastDay : closingDay);
  // On or before this month's closing → the invoice closes this month; after it
  // → the purchase rolls onto next month's invoice.
  return d.isAfter(close)
      ? DateTime(d.year, d.month + 1, 1)
      : DateTime(d.year, d.month, 1);
}
