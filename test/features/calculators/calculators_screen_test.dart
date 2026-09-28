// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/calculators/domain/models/calculation_draft.dart';
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/features/calculators/domain/models/product_offer.dart';
import 'package:saldocerto/features/calculators/domain/models/unit_price_comparison.dart';
import 'package:saldocerto/features/calculators/presentation/adapters/expense_sheet_export_adapter.dart';
import 'package:saldocerto/features/calculators/presentation/screens/calculators_screen.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Test-only switch for the signed-in account.
class _Uid extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  void set(String? uid) => state = uid;
}

final _uidProvider = NotifierProvider<_Uid, String?>(_Uid.new);

Future<void> _pump(WidgetTester tester, {Map<String, Object> prefs = const {}}) async {
  SharedPreferences.setMockInitialValues(prefs);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [authUserIdProvider.overrideWith((ref) => ref.watch(_uidProvider))],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: CalculatorsScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _type(WidgetTester tester, String key, String text) async {
  await tester.enterText(find.byKey(ValueKey(key)), text);
  await tester.pump();
}

bool _hasFocus(WidgetTester tester, String key) => tester
    .widget<EditableText>(find.descendant(of: find.byKey(ValueKey(key)), matching: find.byType(EditableText)))
    .focusNode
    .hasFocus;

void main() {
  group('Mercado', () {
    testWidgets('opens focused on product A price, with the idle hint', (tester) async {
      await _pump(tester);
      expect(_hasFocus(tester, 'calc_a_price'), isTrue);
      expect(find.text('Preencha preço e quantidade dos dois produtos para comparar.'), findsOneWidget);
    });

    testWidgets('computes while typing and offers to log the expense', (tester) async {
      await _pump(tester);
      await _type(tester, 'calc_a_price', '12,00');
      await _type(tester, 'calc_a_quantity', '1000');
      await _type(tester, 'calc_b_price', '5,50');
      await _type(tester, 'calc_b_quantity', '500');
      await tester.pumpAndSettle();

      expect(find.text('Produto B sai 8,3% mais barato por kg'), findsOneWidget);
      expect(find.text('Registrar como despesa'), findsOneWidget);
    });

    testWidgets('an unparseable value shows the error only on that field', (tester) async {
      await _pump(tester);
      await _type(tester, 'calc_a_price', '1,2,3');
      await tester.pumpAndSettle();

      // Inline under the field (the card has its own longer sentence).
      expect(find.text('Número inválido'), findsOneWidget);
      expect(find.textContaining('Corrija o campo destacado'), findsOneWidget);
    });

    testWidgets('an account switch clears the typed fields, not just the result', (tester) async {
      await _pump(tester);
      await _type(tester, 'calc_a_price', '12,00');
      expect(find.text('12,00'), findsOneWidget);

      final container = ProviderScope.containerOf(tester.element(find.byType(CalculatorsScreen)));
      container.read(_uidProvider.notifier).set('user-b');
      await tester.pumpAndSettle();

      expect(find.text('12,00'), findsNothing);
    });
  });

  group('Combustível', () {
    testWidgets('ethanol × gasoline by the 70% rule', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Combustível'));
      await tester.pumpAndSettle();

      await _type(tester, 'calc_ethanol', '3,20');
      await _type(tester, 'calc_gasoline', '5,00');
      await tester.pumpAndSettle();

      expect(find.text('Abasteça com etanol'), findsOneWidget);
    });

    testWidgets('the saved car pre-fills the mileage fields and turns custom mode on', (tester) async {
      await _pump(
        tester,
        prefs: {'calculators_vehicle_profile__user-a': '{"ethanolKmPerLiter":7.5,"gasolineKmPerLiter":10.8}'},
      );
      await tester.tap(find.text('Combustível'));
      await tester.pumpAndSettle();

      expect(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value, isTrue);
      expect(find.text('7,5'), findsOneWidget);
      expect(find.text('10,8'), findsOneWidget);
    });

    testWidgets('regular × premium projects the full-tank difference', (tester) async {
      await _pump(tester);
      await tester.tap(find.text('Combustível'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Comum × Aditivada'));
      await tester.pumpAndSettle();

      await _type(tester, 'calc_regular', '5,89');
      await _type(tester, 'calc_premium', '6,19');
      await _type(tester, 'calc_tank', '50');
      await tester.pumpAndSettle();

      expect(find.text('A aditivada custa 5,1% a mais'), findsOneWidget);
      // Formatters.money uses a non-breaking space after "R$".
      expect(find.textContaining('Tanque de 50 L:'), findsOneWidget);
      expect(find.textContaining('15,00'), findsOneWidget);
    });
  });

  group('expenseDescriptionFor', () {
    final l10n = lookupAppLocalizations(const Locale('pt'));

    test('shelf purchase mentions the savings', () {
      final draft = ShelfPurchaseDraft.fromComparison(
        const UnitPriceComparison(
          offerA: ProductOffer(price: 12, quantity: 1, unit: MeasureUnit.kilogram),
          offerB: ProductOffer(price: 5.5, quantity: 500, unit: MeasureUnit.gram),
          reference: ReferenceQuantity.perKg,
          referencePriceA: 12,
          referencePriceB: 11,
          cheaper: ComparedOption.b,
          savingsFraction: 1 / 12,
          savedAmount: 0.5,
        ),
      );
      final text = expenseDescriptionFor(l10n, draft);
      expect(text, startsWith('Compra no mercado · economia de'));
      expect(text, contains('0,50'));
    });

    test('fuel without savings is just the fuel', () {
      const draft = FuelPurchaseDraft(fuel: FuelKind.regularGasoline, pricePerLiter: 5.89);
      expect(expenseDescriptionFor(l10n, draft), 'Abastecimento (gasolina comum)');
      expect(draft.amount, 0); // no tank → the form opens with an empty amount
    });
  });
}
