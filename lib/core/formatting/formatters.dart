// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import 'currency.dart';

/// pt-BR money and date formatting used across the app.
///
/// The active [currency] controls the symbol shown by [money]/[moneyCompact];
/// number grouping stays pt-BR. Set it once at startup and whenever the user
/// changes currency (see `core/formatting/currency_provider.dart`).
class Formatters {
  const Formatters._();

  static AppCurrency _currencyInfo = AppCurrency.brl;

  static NumberFormat _currency = _buildCurrency(AppCurrency.brl);
  static NumberFormat _compactCurrency = _buildCompact(AppCurrency.brl);

  static NumberFormat _buildCurrency(AppCurrency c) =>
      NumberFormat.currency(locale: 'pt_BR', symbol: c.symbol);
  static NumberFormat _buildCompact(AppCurrency c) =>
      NumberFormat.compactCurrency(locale: 'pt_BR', symbol: c.symbol);

  /// The currency used to format money. Changing it rebuilds the formatters.
  static AppCurrency get currency => _currencyInfo;
  static set currency(AppCurrency c) {
    if (c.code == _currencyInfo.code) return;
    _currencyInfo = c;
    _currency = _buildCurrency(c);
    _compactCurrency = _buildCompact(c);
  }

  static final DateFormat _date = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _monthYear = DateFormat("MMMM 'de' yyyy", 'pt_BR');
  static final DateFormat _monthShort = DateFormat('MMM/yy', 'pt_BR');

  /// `R$ 1.234,56` (symbol follows the active [currency]).
  static String money(num value) => _currency.format(value);

  /// `R$ 1,2 mil` — for tight spaces like chart labels.
  static String moneyCompact(num value) => _compactCurrency.format(value);

  /// Masked money representation respecting active currency symbol: e.g. `R$ •••••`.
  static String masked() => '${currency.symbol} •••••';

  /// `31/07/2026`
  static String date(DateTime value) => _date.format(value);

  /// `julho de 2026`
  static String monthYear(DateTime value) => _monthYear.format(value);

  /// `jul/26` — for chart axis labels.
  static String monthShort(DateTime value) => _monthShort.format(value);

  /// `2026-07-31` — ISO date-only (`yyyy-MM-dd`) for Postgres `date` columns and
  /// range filters. Locale-independent; the single source for this format.
  static String isoDate(DateTime d) => '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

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
