// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/purchases/pix_payload.dart';

void main() {
  group('pixCrc16', () {
    test('matches the CRC-16/CCITT-FALSE reference vector', () {
      expect(pixCrc16('123456789'), '29B1');
    });

    test('is always 4 uppercase hex chars', () {
      final crc = pixCrc16('br.gov.bcb.pix');
      expect(crc, matches(RegExp(r'^[0-9A-F]{4}$')));
    });
  });

  group('buildPixCopiaECola', () {
    const key = '00000000-0000-0000-0000-000000000000';

    test('starts with the EMV format indicator and embeds the pix key', () {
      final code = buildPixCopiaECola(
        key: key,
        merchantName: 'SaldoCerto',
        merchantCity: 'Sao Paulo',
        amount: 9.90,
      );
      expect(code, startsWith('000201'));
      expect(code, contains('br.gov.bcb.pix'));
      expect(code, contains(key));
      // Amount field: id 54, length 04, value 9.90.
      expect(code, contains('54049.90'));
      // Currency BRL.
      expect(code, contains('5303986'));
    });

    test('ends with a CRC that checks out over the rest of the payload', () {
      final code = buildPixCopiaECola(
        key: key,
        merchantName: 'SaldoCerto',
        merchantCity: 'Sao Paulo',
        amount: 9.90,
      );
      final withoutCrc = code.substring(0, code.length - 4);
      final crc = code.substring(code.length - 4);
      expect(withoutCrc, endsWith('6304'));
      expect(pixCrc16(withoutCrc), crc);
    });

    test('strips accents and uppercases the merchant name', () {
      final code = buildPixCopiaECola(
        key: key,
        merchantName: 'Joãozinho Café',
        merchantCity: 'São Paulo',
        amount: 1.00,
      );
      expect(code, contains('JOAOZINHO CAFE'));
      expect(code, contains('SAO PAULO'));
    });

    test('omits the amount field when no amount is given', () {
      final code = buildPixCopiaECola(
        key: key,
        merchantName: 'Fulano',
        merchantCity: 'Sao Paulo',
      );
      expect(code, isNot(contains('5303986' '54')));
    });
  });
}
