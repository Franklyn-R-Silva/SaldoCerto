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

    test('returns null for empty input', () {
      expect(Formatters.parseAmount('   '), isNull);
    });
  });
}
