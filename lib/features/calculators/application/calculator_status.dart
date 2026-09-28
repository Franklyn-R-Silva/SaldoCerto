// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/calculators/domain/models/calc_outcome.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';

/// What a calculator screen shows while the user types. The math is
/// synchronous and O(1), so there is no "loading" here — a spinner between
/// keystrokes would only add friction:
/// - [CalculatorIdle]: some required field is still empty (or 0, mid-typing);
/// - [CalculatorInvalid]: a field holds something unusable → inline error;
/// - [CalculatorReady]: the computed [CalculatorReady.result].
sealed class CalculatorStatus<T> {
  const CalculatorStatus();

  /// The error to show under [field], or null when that field is fine.
  CalculatorError? errorFor(CalcField field) => switch (this) {
    CalculatorInvalid(:final error) when error.field == field => error,
    _ => null,
  };
}

final class CalculatorIdle<T> extends CalculatorStatus<T> {
  const CalculatorIdle();
}

final class CalculatorInvalid<T> extends CalculatorStatus<T> {
  const CalculatorInvalid(this.error);

  final CalculatorError error;
}

final class CalculatorReady<T> extends CalculatorStatus<T> {
  const CalculatorReady(this.result);

  final T result;
}

/// One text field read while the user types: a usable number, nothing yet
/// (`value == null`, `error == null`), or an error for that field.
typedef FieldReading = ({double? value, CalculatorError? error});

/// Reads [raw] with the app's pt-BR parser ([Formatters.parseAmount]).
///
/// Empty and zero are "not yet" rather than errors: typing "0,89" passes
/// through "0" and "0,", and flashing a red "must be positive" on the first
/// keystroke would be wrong. Text that doesn't parse, or overflows to
/// infinity, is an [InvalidNumber] right away.
FieldReading readField(String raw, CalcField field) {
  if (raw.trim().isEmpty) return (value: null, error: null);
  final value = Formatters.parseAmount(raw);
  if (value == null || !value.isFinite) return (value: null, error: InvalidNumber(field));
  if (value == 0) return (value: null, error: null);
  if (value < 0) return (value: null, error: NonPositiveValue(field));
  return (value: value, error: null);
}

/// The first error among [readings], in field order — shown before "fill in
/// the rest", so the user sees what to fix even with other fields empty.
CalculatorError? firstError(Iterable<FieldReading> readings) {
  for (final r in readings) {
    final error = r.error;
    if (error != null) return error;
  }
  return null;
}

/// Maps a domain outcome onto the screen status.
CalculatorStatus<T> statusFrom<T>(CalcOutcome<T> outcome) => switch (outcome) {
  CalcOk(:final value) => CalculatorReady<T>(value),
  CalcRejected(:final error) => CalculatorInvalid<T>(error),
};
