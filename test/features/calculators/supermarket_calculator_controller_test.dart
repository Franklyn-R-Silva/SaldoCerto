// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/calculators/application/calculator_status.dart';
import 'package:saldocerto/features/calculators/application/supermarket_calculator_controller.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/features/calculators/domain/models/unit_price_comparison.dart';

/// Test-only switch for the signed-in account.
class _Uid extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? uid) => state = uid;
}

final _uidProvider = NotifierProvider<_Uid, String?>(_Uid.new);

ProviderContainer _container() {
  final c = ProviderContainer(overrides: [authUserIdProvider.overrideWith((ref) => ref.watch(_uidProvider))]);
  addTearDown(c.dispose);
  // autoDispose: keep a listener, or the state resets between reads.
  c.listen(supermarketCalculatorProvider, (_, _) {});
  return c;
}

void main() {
  test('starts idle, with grams for both products', () {
    final c = _container();
    final s = c.read(supermarketCalculatorProvider);
    expect(s.status, isA<CalculatorIdle<UnitPriceComparison>>());
    expect(s.dimension, MeasureDimension.mass);
    expect(s.unitA, MeasureUnit.gram);
    expect(s.unitB, MeasureUnit.gram);
    expect(s.draft, isNull);
  });

  test('fills both products → ready, and the draft is the cheaper pack', () {
    final c = _container();
    c.read(supermarketCalculatorProvider.notifier)
      ..setPriceA('12,00')
      ..setQuantityA('1')
      ..setUnitA(MeasureUnit.kilogram)
      ..setPriceB('5,50')
      ..setQuantityB('500');

    final s = c.read(supermarketCalculatorProvider);
    final status = s.status;
    expect(status, isA<CalculatorReady<UnitPriceComparison>>());
    final result = (status as CalculatorReady<UnitPriceComparison>).result;
    expect(result.cheaper, ComparedOption.b);
    expect(result.savingsFraction, closeTo(1 / 12, 1e-9));
    expect(s.draft?.amount, 5.5);
    expect(s.draft?.savedAmount, closeTo(0.5, 1e-9));
  });

  test('"0" mid-typing stays idle — no red error on the first keystroke', () {
    final c = _container();
    c.read(supermarketCalculatorProvider.notifier)
      ..setPriceA('0')
      ..setQuantityA('500')
      ..setPriceB('4')
      ..setQuantityB('400');
    expect(c.read(supermarketCalculatorProvider).status, isA<CalculatorIdle<UnitPriceComparison>>());
  });

  test('unparseable text → invalid on that field, even with others empty', () {
    final c = _container();
    c.read(supermarketCalculatorProvider.notifier).setPriceA('1,2,3');
    final status = c.read(supermarketCalculatorProvider).status;
    expect(status, isA<CalculatorInvalid<UnitPriceComparison>>());
    expect(status.errorFor(CalcField.priceA), const InvalidNumber(CalcField.priceA));
    expect(status.errorFor(CalcField.priceB), isNull);
  });

  test('clearing a field after a result goes back to idle', () {
    final c = _container();
    final vm = c.read(supermarketCalculatorProvider.notifier)
      ..setPriceA('3')
      ..setQuantityA('200')
      ..setPriceB('5')
      ..setQuantityB('395');
    expect(c.read(supermarketCalculatorProvider).status, isA<CalculatorReady<UnitPriceComparison>>());
    vm.setPriceB('');
    expect(c.read(supermarketCalculatorProvider).status, isA<CalculatorIdle<UnitPriceComparison>>());
  });

  test('switching dimension resets both units and recomputes', () {
    final c = _container();
    c.read(supermarketCalculatorProvider.notifier)
      ..setPriceA('9')
      ..setQuantityA('6')
      ..setPriceB('16,80')
      ..setQuantityB('12')
      ..setDimension(MeasureDimension.count);

    final s = c.read(supermarketCalculatorProvider);
    expect(s.unitA, MeasureUnit.unit);
    expect(s.unitB, MeasureUnit.unit);
    final status = s.status;
    expect(status, isA<CalculatorReady<UnitPriceComparison>>());
    expect((status as CalculatorReady<UnitPriceComparison>).result.reference, ReferenceQuantity.perUnit);
  });

  test('account change resets the inputs (CLAUDE.md § Account isolation)', () {
    final c = _container();
    c.read(supermarketCalculatorProvider.notifier).setPriceA('12');
    expect(c.read(supermarketCalculatorProvider).priceA, '12');

    c.read(_uidProvider.notifier).set('user-b');

    expect(c.read(supermarketCalculatorProvider).priceA, isEmpty);
  });
}
