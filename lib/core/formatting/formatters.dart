// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import 'package:saldocerto/core/formatting/currency.dart';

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

  static NumberFormat _buildCurrency(AppCurrency c) => NumberFormat.currency(locale: 'pt_BR', symbol: c.symbol);
  static NumberFormat _buildCompact(AppCurrency c) => NumberFormat.compactCurrency(locale: 'pt_BR', symbol: c.symbol);

  /// The currency used to format money. Changing it rebuilds the formatters.
  static AppCurrency get currency => _currencyInfo;
  static set currency(AppCurrency c) {
    if (c.code == _currencyInfo.code) return;
    _currencyInfo = c;
    _currency = _buildCurrency(c);
    _compactCurrency = _buildCompact(c);
  }

  static final NumberFormat _decimal = NumberFormat.decimalPattern('pt_BR');
  static final NumberFormat _percent = NumberFormat.decimalPercentPattern(locale: 'pt_BR', decimalDigits: 1);

  static final DateFormat _date = DateFormat('dd/MM/yyyy', 'pt_BR');
  static final DateFormat _dayHeader = DateFormat('EEE, dd/MM', 'pt_BR');
  static final DateFormat _monthYear = DateFormat("MMMM 'de' yyyy", 'pt_BR');
  static final DateFormat _monthShort = DateFormat('MMM/yy', 'pt_BR');

  /// `R$ 1.234,56` (symbol follows the active [currency]).
  static String money(num value) => _currency.format(value);

  /// `R$ 1,2 mil` — for tight spaces like chart labels.
  static String moneyCompact(num value) => _compactCurrency.format(value);

  /// `1.500` / `7,5` — a plain pt-BR number (quantities, km/l, liters), up to
  /// 3 decimals. The output round-trips through [parseAmount].
  static String decimal(num value) => _decimal.format(value);

  /// `8,3%` — a fraction (0.083) as a pt-BR percentage with one decimal.
  static String percent(double fraction) => _percent.format(fraction);

  /// Masked money representation respecting active currency symbol: e.g. `R$ •••••`.
  static String masked() => '${currency.symbol} •••••';

  /// `31/07/2026`
  static String date(DateTime value) => _date.format(value);

  /// `seg, 14/07` — weekday + day/month, for day-group headers in lists.
  static String dayHeader(DateTime value) => _dayHeader.format(value);

  /// `julho de 2026`
  static String monthYear(DateTime value) => _monthYear.format(value);

  /// `jul/26` — for chart axis labels.
  static String monthShort(DateTime value) => _monthShort.format(value);

  /// `2026-07-31` — ISO date-only (`yyyy-MM-dd`) for Postgres `date` columns and
  /// range filters. Locale-independent; the single source for this format.
  static String isoDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  /// `12.345.678/0001-90` — a CNPJ typed with or without punctuation.
  ///
  /// Returns the input unchanged when it does not have exactly 14 digits, so a
  /// partially filled or foreign identifier is shown as the user typed it
  /// instead of being mangled into a wrong-looking mask.
  static String cnpj(String raw) {
    final d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.length != 14) return raw.trim();
    return '${d.substring(0, 2)}.${d.substring(2, 5)}.${d.substring(5, 8)}'
        '/${d.substring(8, 12)}-${d.substring(12)}';
  }

  /// `(11) 98765-4321` (mobile) or `(11) 3456-7890` (landline). Any other digit
  /// count is returned as typed — the same rule as [cnpj].
  static String phone(String raw) {
    final d = raw.replaceAll(RegExp(r'\D'), '');
    return switch (d.length) {
      11 => '(${d.substring(0, 2)}) ${d.substring(2, 7)}-${d.substring(7)}',
      10 => '(${d.substring(0, 2)}) ${d.substring(2, 6)}-${d.substring(6)}',
      _ => raw.trim(),
    };
  }

  /// Parse a user-typed amount into a double.
  ///
  /// pt-BR convention: `.` groups thousands, `,` is the decimal separator
  /// (`1.234,56` → 1234.56). But `.` as a decimal point is extremely common
  /// muscle memory (English keyboards, pasted values), and the naive "strip all
  /// dots" rule turned `10.50` into `1050` — a silent 100× error on a *money*
  /// value. So when there is no comma, a lone dot with 1–2 trailing digits is
  /// read as a decimal point; 3-digit groups (`1.234`) and multiple dots
  /// (`1.234.567`) stay thousands separators.
  static double? parseAmount(String input) {
    var text = input.trim();
    if (text.isEmpty) return null;
    text = text.replaceAll(RegExp(r'[^\d,.-]'), '');

    if (text.contains(',') && text.lastIndexOf('.') > text.lastIndexOf(',')) {
      // Both, with the dot last → a pasted en-US value (1,234.56): commas are
      // thousands and the dot is the decimal point.
      text = text.replaceAll(',', '');
    } else if (text.contains(',')) {
      // Comma present → pt-BR: dots are thousands, comma decimal.
      text = text.replaceAll('.', '').replaceAll(',', '.');
    } else {
      final dotCount = '.'.allMatches(text).length;
      if (dotCount > 1) {
        // Several dots can only be thousands separators (1.234.567).
        text = text.replaceAll('.', '');
      } else if (dotCount == 1) {
        final dotIndex = text.indexOf('.');
        final decimals = text.length - dotIndex - 1;
        final intPart = text.substring(0, dotIndex);
        // A single dot followed by exactly 3 digits is a thousands group
        // (1.234); otherwise it's the decimal point (10.50, 0.99). Exception: a
        // zero or empty integer part can't be a thousands prefix — "0.100" is
        // ten cents, not one hundred — so keep the dot as the decimal point.
        final zeroPrefix = intPart.isEmpty || int.tryParse(intPart) == 0;
        if (decimals == 3 && !zeroPrefix) text = text.replaceAll('.', '');
      }
    }
    return double.tryParse(text);
  }
}
