/// A display currency the user can choose. Only the **symbol** changes; the
/// number grouping stays pt-BR (`1.234,56`) so money input parsing
/// (`MoneyField` + `Formatters.parseAmount`) keeps working unchanged.
class AppCurrency {
  const AppCurrency({
    required this.code,
    required this.symbol,
  });

  /// ISO 4217 code stored in `profiles.currency` (e.g. `BRL`).
  final String code;

  /// Display symbol (e.g. `R$`, `US$`, `€`). The picker's human label is
  /// localized separately (see `currencyLabel` in the settings screen).
  final String symbol;

  static const brl = AppCurrency(code: 'BRL', symbol: r'R$');
  static const usd = AppCurrency(code: 'USD', symbol: r'US$');
  static const eur = AppCurrency(code: 'EUR', symbol: '€');
  static const gbp = AppCurrency(code: 'GBP', symbol: '£');

  static const List<AppCurrency> all = [brl, usd, eur, gbp];

  /// Resolves a stored code, falling back to Real for unknown/legacy values.
  static AppCurrency fromCode(String? code) =>
      all.firstWhere((c) => c.code == code, orElse: () => brl);
}
