// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';

/// What a calculator use case returns: either a computed value or the reason it
/// could not compute one.
///
/// A sealed result instead of throwing, because the calculators run on every
/// keystroke — a half-typed or invalid field is an expected state, not an
/// exceptional one, and the UI must branch on it exhaustively. (I/O failures in
/// the rest of the app still throw `Failure`; nothing here does I/O.)
sealed class CalcOutcome<T> {
  const CalcOutcome();
}

/// The inputs were valid and [value] was computed.
final class CalcOk<T> extends CalcOutcome<T> {
  const CalcOk(this.value);

  final T value;
}

/// The inputs were rejected; [error] names the offending field.
final class CalcRejected<T> extends CalcOutcome<T> {
  const CalcRejected(this.error);

  final CalculatorError error;
}
