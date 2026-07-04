// Package imports:
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

// Project imports:
import 'package:saldocerto/core/formatting/currency.dart';
import 'package:saldocerto/core/formatting/formatters.dart';

void main() {
  // DateFormat needs the pt-BR locale data loaded (the app does this at startup).
  setUpAll(() => initializeDateFormatting('pt_BR', null));

  // Money formatting follows the active currency symbol; restore the default.
  tearDown(() => Formatters.currency = AppCurrency.brl);

  group('isoDate', () {
    test('formats yyyy-MM-dd zero-padded', () {
      expect(Formatters.isoDate(DateTime(2026, 7, 5)), '2026-07-05');
      expect(Formatters.isoDate(DateTime(2026, 12, 31)), '2026-12-31');
    });

    test('pads single-digit month and day', () {
      expect(Formatters.isoDate(DateTime(2026, 1, 9)), '2026-01-09');
    });
  });

  group('money', () {
    test('groups thousands and uses comma decimals (pt-BR)', () {
      // The space after the symbol is a non-breaking space, so match loosely.
      final s = Formatters.money(1234.56);
      expect(s, contains('1.234,56'));
      expect(s, contains(r'R$'));
    });

    test('follows the active currency symbol', () {
      Formatters.currency = AppCurrency.usd;
      expect(Formatters.money(10), startsWith(r'US$'));
    });

    test('masked hides the amount but keeps the symbol', () {
      expect(Formatters.masked(), startsWith('R\$'));
      expect(Formatters.masked(), contains('•'));
    });
  });

  group('date formatting', () {
    test('date is dd/MM/yyyy', () {
      expect(Formatters.date(DateTime(2026, 7, 31)), '31/07/2026');
    });

    test('monthYear and monthShort are pt-BR', () {
      expect(Formatters.monthYear(DateTime(2026, 7, 1)), 'julho de 2026');
      final short = Formatters.monthShort(DateTime(2026, 7, 1)).toLowerCase();
      expect(short, contains('jul'));
      expect(short, contains('26'));
    });
  });

  group('parseAmount edge cases', () {
    test('parses negatives', () {
      expect(Formatters.parseAmount('-50,00'), -50.0);
    });

    test('strips currency symbols and thousands separators', () {
      expect(Formatters.parseAmount('R\$ 1.234,56'), 1234.56);
    });

    test('returns null for empty or malformed input', () {
      expect(Formatters.parseAmount(''), isNull);
      expect(Formatters.parseAmount('abc'), isNull);
    });
  });
}
