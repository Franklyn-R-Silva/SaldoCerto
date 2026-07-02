// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/formatting/currency.dart';
import 'package:saldocerto/core/formatting/formatters.dart';

void main() {
  group('AppCurrency.fromCode', () {
    test('resolves known ISO codes', () {
      expect(AppCurrency.fromCode('USD').code, 'USD');
      expect(AppCurrency.fromCode('EUR').symbol, '€');
    });

    test('falls back to BRL for null or unknown codes', () {
      expect(AppCurrency.fromCode(null).code, 'BRL');
      expect(AppCurrency.fromCode('XYZ').code, 'BRL');
    });
  });

  group('Formatters currency symbol', () {
    tearDown(() => Formatters.currency = AppCurrency.brl);

    test('money uses the active currency symbol', () {
      Formatters.currency = AppCurrency.brl;
      expect(Formatters.money(1234.56), contains(r'R$'));

      Formatters.currency = AppCurrency.usd;
      expect(Formatters.money(1234.56), contains(r'US$'));

      Formatters.currency = AppCurrency.eur;
      expect(Formatters.money(10), contains('€'));
    });

    test('setting the same currency is a no-op', () {
      Formatters.currency = AppCurrency.brl;
      Formatters.currency = AppCurrency.brl;
      expect(Formatters.currency.code, 'BRL');
    });
  });
}
