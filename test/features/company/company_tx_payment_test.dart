// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

void main() {
  group('PaymentMethod', () {
    test('fromName round-trips each known value', () {
      for (final m in PaymentMethod.values) {
        expect(PaymentMethod.fromName(m.name), m);
      }
    });

    test('unknown or null names map to null', () {
      expect(PaymentMethod.fromName(null), isNull);
      expect(PaymentMethod.fromName('crypto'), isNull);
    });
  });

  group('CompanyTx payment method + pro-labore', () {
    test('insertMap omits payment_method when null; defaults pro-labore false',
        () {
      final map = CompanyTx.insertMap(
        companyId: 'c1',
        createdBy: 'u1',
        amount: 100,
        description: 'x',
        occurredOn: DateTime(2026, 3, 1),
      );
      expect(map.containsKey('payment_method'), isFalse);
      expect(map['is_pro_labore'], false);
    });

    test('insertMap writes the payment method name and the pro-labore flag', () {
      final map = CompanyTx.insertMap(
        companyId: 'c1',
        createdBy: 'u1',
        amount: 100,
        description: 'x',
        occurredOn: DateTime(2026, 3, 1),
        paymentMethod: PaymentMethod.pix,
        isProLabore: true,
      );
      expect(map['payment_method'], 'pix');
      expect(map['is_pro_labore'], true);
    });

    test('fromMap reads payment_method and is_pro_labore', () {
      final tx = CompanyTx.fromMap({
        'id': '1',
        'company_id': 'c1',
        'amount': 50,
        'occurred_on': '2026-03-01',
        'type': 'expense',
        'status': 'settled',
        'payment_method': 'boleto',
        'is_pro_labore': true,
      });
      expect(tx.paymentMethod, PaymentMethod.boleto);
      expect(tx.isProLabore, isTrue);
    });
  });
}
