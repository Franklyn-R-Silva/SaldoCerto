// Package imports:
import 'package:intl/intl.dart';

/// pt-BR money and date formatting used across the app.
class Formatters {
  const Formatters._();

  static final NumberFormat _currency =
      NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');

  static final NumberFormat _compactCurrency =
      NumberFormat.compactCurrency(locale: 'pt_BR', symbol: r'R$');

  static final DateFormat _date = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _monthYear = DateFormat("MMMM 'de' yyyy", 'pt_BR');
  static final DateFormat _monthShort = DateFormat('MMM/yy', 'pt_BR');

  /// `R$ 1.234,56`
  static String money(num value) => _currency.format(value);

  /// `R$ 1,2 mil` — for tight spaces like chart labels.
  static String moneyCompact(num value) => _compactCurrency.format(value);

  /// `31/07/2026`
  static String date(DateTime value) => _date.format(value);

  /// `julho de 2026`
  static String monthYear(DateTime value) => _monthYear.format(value);

  /// `jul/26` — for chart axis labels.
  static String monthShort(DateTime value) => _monthShort.format(value);

  /// Parse a user-typed amount like `1.234,56` or `1234,56` into a double.
  static double? parseAmount(String input) {
    var text = input.trim();
    if (text.isEmpty) return null;
    text = text.replaceAll(RegExp(r'[^\d,.-]'), '');
    // pt-BR: '.' is a thousands separator, ',' is the decimal separator.
    text = text.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(text);
  }
}
