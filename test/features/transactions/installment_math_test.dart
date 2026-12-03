// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/transactions/domain/installment_math.dart';

void main() {
  group('installmentMonthlyRate', () {
    test('recovers a known Tabela Price rate (5%/mo, 10x)', () {
      // PV 1000 at 5%/mo over 10 parcels → PMT ≈ 129.505.
      final rate = installmentMonthlyRate(
          cashPrice: 1000, parcel: 129.505, count: 10);
      expect(rate, isNotNull);
      expect(rate!, closeTo(0.05, 0.0005));
    });

    test('recovers a known Tabela Price rate (3%/mo, 12x)', () {
      // PV 1000 at 3%/mo over 12 parcels → PMT ≈ 100.462.
      final rate = installmentMonthlyRate(
          cashPrice: 1000, parcel: 100.462, count: 12);
      expect(rate!, closeTo(0.03, 0.0005));
    });

    test('zero when the parcels sum to the cash price (interest-free)', () {
      expect(
          installmentMonthlyRate(cashPrice: 1000, parcel: 100, count: 10), 0);
    });

    test('zero when the plan is actually a discount (total < cash)', () {
      expect(
          installmentMonthlyRate(cashPrice: 1000, parcel: 90, count: 10), 0);
    });

    test('null when the rate would exceed the 100%/month ceiling (unreliable)', () {
      // 12 parcels of 100 (total 1200) for a 10 cash price implies an absurd
      // rate off the chart → null instead of a bogus pinned ~100%.
      expect(installmentMonthlyRate(cashPrice: 10, parcel: 100, count: 12),
          isNull);
    });

    test('null for invalid inputs', () {
      expect(installmentMonthlyRate(cashPrice: 0, parcel: 100, count: 10),
          isNull);
      expect(installmentMonthlyRate(cashPrice: 1000, parcel: 0, count: 10),
          isNull);
      expect(installmentMonthlyRate(cashPrice: 1000, parcel: 100, count: 0),
          isNull);
    });
  });

  group('installmentInterest', () {
    test('total interest is parcels minus the cash price', () {
      expect(
          installmentInterest(cashPrice: 1000, parcel: 120, count: 10), 200);
    });

    test('floors at zero for a discount', () {
      expect(installmentInterest(cashPrice: 1000, parcel: 90, count: 10), 0);
    });
  });
}
