/// A display currency the user can choose. Only the **symbol** changes; the
/// number grouping stays pt-BR (`1.234,56`) so money input parsing
/// (`MoneyField` + `Formatters.parseAmount`) keeps working unchanged.
class AppCurrency {
  const AppCurrency({
    required this.code,
    required this.symbol,
    required this.label,
  });

  /// ISO 4217 code stored in `profiles.currency` (e.g. `BRL`).
  final String code;

  /// Display symbol (e.g. `R$`, `US$`, `€`).
  final String symbol;

  /// Human label for the picker (e.g. `Real (R$)`).
  final String label;

  static const brl = AppCurrency(code: 'BRL', symbol: r'R$', label: 'Real (R\$)');
  static const usd =
      AppCurrency(code: 'USD', symbol: r'US$', label: 'Dólar (US\$)');
  static const eur = AppCurrency(code: 'EUR', symbol: '€', label: 'Euro (€)');
  static const gbp = AppCurrency(code: 'GBP', symbol: '£', label: 'Libra (£)');

  static const List<AppCurrency> all = [brl, usd, eur, gbp];

  /// Resolves a stored code, falling back to Real for unknown/legacy values.
  static AppCurrency fromCode(String? code) =>
      all.firstWhere((c) => c.code == code, orElse: () => brl);
}
