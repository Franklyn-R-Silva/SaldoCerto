// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';

void main() {
  group('Formatters.parseAmount', () {
    test('parses pt-BR formatted amount with thousands + decimals', () {
      expect(Formatters.parseAmount('1.234,56'), 1234.56);
    });

    test('parses a plain integer', () {
      expect(Formatters.parseAmount('50'), 50);
    });

    test('parses a decimal with comma', () {
      expect(Formatters.parseAmount('10,90'), 10.90);
    });

    test('strips currency symbol and spaces', () {
      expect(Formatters.parseAmount(r'R$ 2.000,00'), 2000.0);
    });

    test('reads a pasted en-US amount (dot after the comma) as decimal', () {
      expect(Formatters.parseAmount('1,234.56'), 1234.56);
      expect(Formatters.parseAmount('1,234,567.8'), 1234567.8);
      // pt-BR with both separators is unchanged.
      expect(Formatters.parseAmount('1.234.567,8'), 1234567.8);
    });

    test('returns null for empty input', () {
      expect(Formatters.parseAmount('   '), isNull);
    });

    // A dot used as a decimal point (English muscle memory / pasted values)
    // must not be swallowed as a thousands separator — that turned 10.50 into
    // 1050, a 100x money error.
    test('reads a lone dot with 1-2 trailing digits as a decimal point', () {
      expect(Formatters.parseAmount('10.50'), 10.50);
      expect(Formatters.parseAmount('10.5'), 10.5);
      expect(Formatters.parseAmount('0.99'), 0.99);
      expect(Formatters.parseAmount(r'R$ 100.00'), 100.0);
    });

    test('still reads a 3-digit dot group as thousands (pt-BR)', () {
      expect(Formatters.parseAmount('1.234'), 1234);
      expect(Formatters.parseAmount('1.000'), 1000);
      expect(Formatters.parseAmount('1.234.567'), 1234567);
    });

    // A zero (or empty) integer part can't be a thousands prefix: "0.100" is ten
    // cents, not one hundred. Regression guard for a 1000x parsing error (A8).
    test('a zero-prefixed dot group is a decimal, not thousands', () {
      expect(Formatters.parseAmount('0.100'), 0.1);
      expect(Formatters.parseAmount('0.500'), 0.5);
      expect(Formatters.parseAmount('.100'), 0.1);
    });

    test('comma always wins as the decimal separator', () {
      expect(Formatters.parseAmount('1.234,56'), 1234.56);
      expect(Formatters.parseAmount('1.000,00'), 1000.0);
    });
  });

  group('Formatters.decimal', () {
    test('pt-BR grouping and decimal comma', () {
      expect(Formatters.decimal(1500), '1.500');
      expect(Formatters.decimal(7.5), '7,5');
      expect(Formatters.decimal(50), '50');
    });

    test('round-trips through parseAmount', () {
      for (final v in [1500.0, 7.5, 10.8, 0.25, 1234.5]) {
        expect(Formatters.parseAmount(Formatters.decimal(v)), v);
      }
    });
  });

  group('Formatters.percent', () {
    test('fraction as a one-decimal pt-BR percentage', () {
      expect(Formatters.percent(1 / 12), '8,3%');
      expect(Formatters.percent(0.7), '70,0%');
      expect(Formatters.percent(0), '0,0%');
    });
  });
}
