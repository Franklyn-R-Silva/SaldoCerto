// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calc_outcome.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/features/calculators/domain/models/product_offer.dart';
import 'package:saldocerto/features/calculators/domain/models/unit_price_comparison.dart';
import 'package:saldocerto/features/calculators/domain/usecases/compare_unit_price.dart';

const _compare = CompareUnitPrice();

UnitPriceComparison _ok(ProductOffer a, ProductOffer b) => switch (_compare(a, b)) {
  CalcOk(:final value) => value,
  CalcRejected(:final error) => throw StateError('unexpected rejection: $error'),
};

CalculatorError _rejected(ProductOffer a, ProductOffer b) => switch (_compare(a, b)) {
  CalcOk(:final value) => throw StateError('unexpected result: $value'),
  CalcRejected(:final error) => error,
};

void main() {
  group('CompareUnitPrice', () {
    test('B at R\$ 11/kg vs A at R\$ 12/kg → B is 8,33% cheaper per kg', () {
      final r = _ok(
        const ProductOffer(price: 12, quantity: 1, unit: MeasureUnit.kilogram),
        const ProductOffer(price: 5.5, quantity: 500, unit: MeasureUnit.gram),
      );
      expect(r.cheaper, ComparedOption.b);
      expect(r.savingsFraction, closeTo(1 / 12, 1e-9));
      expect(r.reference, ReferenceQuantity.perKg);
      expect(r.referencePriceA, closeTo(12, 1e-9));
      expect(r.referencePriceB, closeTo(11, 1e-9));
      // 500 g of B cost 5,50; the same 500 g at A's rate would cost 6,00.
      expect(r.savedAmount, closeTo(0.5, 1e-9));
      expect(r.cheaperOffer, r.offerB);
    });

    test('A cheaper → cheaper = a and savings measured on the pricier one', () {
      final r = _ok(
        const ProductOffer(price: 8, quantity: 1, unit: MeasureUnit.liter),
        const ProductOffer(price: 10, quantity: 1000, unit: MeasureUnit.milliliter),
      );
      expect(r.cheaper, ComparedOption.a);
      expect(r.savingsFraction, closeTo(0.2, 1e-9));
      expect(r.reference, ReferenceQuantity.perLiter);
      expect(r.savedAmount, closeTo(2, 1e-9));
    });

    test('reference is per kg when the larger pack reaches 1 kg', () {
      final r = _ok(
        const ProductOffer(price: 6, quantity: 500, unit: MeasureUnit.gram),
        const ProductOffer(price: 11, quantity: 1, unit: MeasureUnit.kilogram),
      );
      expect(r.reference, ReferenceQuantity.perKg);
    });

    test('reference is per 100 g when both packs are under 1 kg', () {
      final r = _ok(
        const ProductOffer(price: 4.2, quantity: 200, unit: MeasureUnit.gram),
        const ProductOffer(price: 7.9, quantity: 395, unit: MeasureUnit.gram),
      );
      expect(r.reference, ReferenceQuantity.per100g);
      expect(r.referencePriceA, closeTo(2.1, 1e-9));
    });

    test('reference is per 100 ml for small volumes', () {
      final r = _ok(
        const ProductOffer(price: 3, quantity: 350, unit: MeasureUnit.milliliter),
        const ProductOffer(price: 5, quantity: 600, unit: MeasureUnit.milliliter),
      );
      expect(r.reference, ReferenceQuantity.per100ml);
    });

    test('count offers are compared per unit', () {
      final r = _ok(
        const ProductOffer(price: 9, quantity: 6, unit: MeasureUnit.unit),
        const ProductOffer(price: 16.8, quantity: 12, unit: MeasureUnit.unit),
      );
      expect(r.reference, ReferenceQuantity.perUnit);
      expect(r.referencePriceA, closeTo(1.5, 1e-9));
      expect(r.referencePriceB, closeTo(1.4, 1e-9));
      expect(r.cheaper, ComparedOption.b);
    });

    test('same unit price → tie with nothing saved', () {
      final r = _ok(
        const ProductOffer(price: 10, quantity: 1, unit: MeasureUnit.kilogram),
        const ProductOffer(price: 5, quantity: 500, unit: MeasureUnit.gram),
      );
      expect(r.cheaper, ComparedOption.tie);
      expect(r.savedAmount, 0);
      expect(r.cheaperOffer, isNull);
    });

    test('difference that rounds to 0,0% is a tie', () {
      // 0,03% apart: the label would read "0,0%", so it must not name a winner.
      final r = _ok(
        const ProductOffer(price: 10, quantity: 1, unit: MeasureUnit.kilogram),
        const ProductOffer(price: 9.997, quantity: 1, unit: MeasureUnit.kilogram),
      );
      expect(r.cheaper, ComparedOption.tie);
    });

    test('non-positive values are rejected on the right field', () {
      const ok = ProductOffer(price: 5, quantity: 1, unit: MeasureUnit.kilogram);
      expect(
        _rejected(const ProductOffer(price: 0, quantity: 1, unit: MeasureUnit.kilogram), ok),
        const NonPositiveValue(CalcField.priceA),
      );
      expect(
        _rejected(const ProductOffer(price: 5, quantity: -1, unit: MeasureUnit.kilogram), ok),
        const NonPositiveValue(CalcField.quantityA),
      );
      expect(
        _rejected(ok, const ProductOffer(price: -2, quantity: 1, unit: MeasureUnit.kilogram)),
        const NonPositiveValue(CalcField.priceB),
      );
      expect(
        _rejected(ok, const ProductOffer(price: 2, quantity: 0, unit: MeasureUnit.kilogram)),
        const NonPositiveValue(CalcField.quantityB),
      );
    });

    test('non-finite values are rejected as invalid numbers', () {
      const ok = ProductOffer(price: 5, quantity: 1, unit: MeasureUnit.kilogram);
      expect(
        _rejected(const ProductOffer(price: double.infinity, quantity: 1, unit: MeasureUnit.kilogram), ok),
        const InvalidNumber(CalcField.priceA),
      );
      expect(
        _rejected(ok, const ProductOffer(price: 5, quantity: double.nan, unit: MeasureUnit.kilogram)),
        const InvalidNumber(CalcField.quantityB),
      );
    });

    test('mass vs volume is rejected as incompatible units', () {
      expect(
        _rejected(
          const ProductOffer(price: 5, quantity: 1, unit: MeasureUnit.kilogram),
          const ProductOffer(price: 5, quantity: 1, unit: MeasureUnit.liter),
        ),
        const IncompatibleUnits(MeasureUnit.kilogram, MeasureUnit.liter),
      );
    });
  });

  group('MeasureUnit', () {
    test('units of a dimension, smallest first', () {
      expect(MeasureUnit.of(MeasureDimension.mass), [MeasureUnit.gram, MeasureUnit.kilogram]);
      expect(MeasureUnit.of(MeasureDimension.volume), [MeasureUnit.milliliter, MeasureUnit.liter]);
      expect(MeasureUnit.of(MeasureDimension.count), [MeasureUnit.unit]);
    });
  });
}
