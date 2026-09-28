// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calc_outcome.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';
import 'package:saldocerto/features/calculators/domain/usecases/compare_fuel_grades.dart';

const _compare = CompareFuelGrades();

FuelGradeResult _ok({required double regular, required double premium, double? tank}) =>
    switch (_compare(regularPrice: regular, premiumPrice: premium, tankLiters: tank)) {
      CalcOk(:final value) => value,
      CalcRejected(:final error) => throw StateError('unexpected rejection: $error'),
    };

CalculatorError _rejected({required double regular, required double premium, double? tank}) =>
    switch (_compare(regularPrice: regular, premiumPrice: premium, tankLiters: tank)) {
      CalcOk(:final value) => throw StateError('unexpected result: $value'),
      CalcRejected(:final error) => error,
    };

void main() {
  group('CompareFuelGrades', () {
    test('premium 6,19 vs regular 5,89 on a 50 L tank → R\$ 15,00 more, 5,09%', () {
      final r = _ok(regular: 5.89, premium: 6.19, tank: 50);
      expect(r.cheaper, GradeChoice.regular);
      expect(r.diffPerLiter, closeTo(0.30, 1e-9));
      expect(r.diffFraction, closeTo(0.30 / 5.89, 1e-9));
      expect(r.tankLiters, 50);
      expect(r.extraToFillTank, closeTo(15, 1e-9));
      expect(r.fullTankRegular, closeTo(294.5, 1e-9));
      expect(r.fullTankPremium, closeTo(309.5, 1e-9));
    });

    test('no tank informed → still a result, tank projections null', () {
      final r = _ok(regular: 5.89, premium: 6.19);
      expect(r.cheaper, GradeChoice.regular);
      expect(r.tankLiters, isNull);
      expect(r.extraToFillTank, isNull);
      expect(r.fullTankRegular, isNull);
      expect(r.fullTankPremium, isNull);
    });

    test('premium on sale → cheaper = premium with absolute values', () {
      final r = _ok(regular: 6.00, premium: 5.88, tank: 40);
      expect(r.cheaper, GradeChoice.premium);
      expect(r.diffPerLiter, closeTo(0.12, 1e-9));
      expect(r.diffFraction, closeTo(0.12 / 5.88, 1e-9));
      expect(r.extraToFillTank, closeTo(4.8, 1e-9));
    });

    test('same price → tie', () {
      final r = _ok(regular: 5.99, premium: 5.99, tank: 45);
      expect(r.cheaper, GradeChoice.tie);
      expect(r.diffPerLiter, 0);
      expect(r.extraToFillTank, 0);
    });

    test('invalid inputs are rejected on the right field', () {
      expect(_rejected(regular: 0, premium: 6), const NonPositiveValue(CalcField.regularPrice));
      expect(_rejected(regular: 5, premium: -6), const NonPositiveValue(CalcField.premiumPrice));
      expect(_rejected(regular: 5, premium: 6, tank: 0), const NonPositiveValue(CalcField.tankLiters));
      expect(_rejected(regular: 5, premium: 6, tank: double.nan), const InvalidNumber(CalcField.tankLiters));
    });
  });
}
