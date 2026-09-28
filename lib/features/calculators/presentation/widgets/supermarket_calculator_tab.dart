// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/widgets/info_hint.dart';
import 'package:saldocerto/core/widgets/money_field.dart';
import 'package:saldocerto/features/calculators/application/supermarket_calculator_controller.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/measure_unit.dart';
import 'package:saldocerto/features/calculators/domain/models/unit_price_comparison.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/calculation_result_card.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/calculator_labels.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/decimal_input_field.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/export_actions.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// "Mercado": compares two shelf offers by unit price while the user types.
///
/// The result card is pinned above the fields so it stays visible with the
/// keyboard open (autofocus opens it right away). Kept alive across tab
/// switches: the text controllers live here, the values in the ViewModel.
class SupermarketCalculatorTab extends ConsumerStatefulWidget {
  const SupermarketCalculatorTab({super.key, required this.exporters});

  final List<CalculationExporterFactory> exporters;

  @override
  ConsumerState<SupermarketCalculatorTab> createState() => _SupermarketCalculatorTabState();
}

class _SupermarketCalculatorTabState extends ConsumerState<SupermarketCalculatorTab>
    with AutomaticKeepAliveClientMixin {
  late final TextEditingController _priceA;
  late final TextEditingController _quantityA;
  late final TextEditingController _priceB;
  late final TextEditingController _quantityB;
  final _quantityAFocus = FocusNode();
  final _priceBFocus = FocusNode();
  final _quantityBFocus = FocusNode();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    // The ViewModel is the source of truth: refill from it if rebuilt.
    final s = ref.read(supermarketCalculatorProvider);
    _priceA = TextEditingController(text: s.priceA);
    _quantityA = TextEditingController(text: s.quantityA);
    _priceB = TextEditingController(text: s.priceB);
    _quantityB = TextEditingController(text: s.quantityB);
  }

  @override
  void dispose() {
    _priceA.dispose();
    _quantityA.dispose();
    _priceB.dispose();
    _quantityB.dispose();
    _quantityAFocus.dispose();
    _priceBFocus.dispose();
    _quantityBFocus.dispose();
    super.dispose();
  }

  bool _differs(SupermarketCalculatorState s) =>
      _priceA.text != s.priceA ||
      _quantityA.text != s.quantityA ||
      _priceB.text != s.priceB ||
      _quantityB.text != s.quantityB;

  /// Writes the ViewModel's text back into the fields (e.g. after an account
  /// switch rebuilds it blank). Never differs while typing — onChanged already
  /// made both equal — so this only runs on external resets.
  void _mirror() {
    if (!mounted) return;
    final s = ref.read(supermarketCalculatorProvider);
    for (final (c, text) in [
      (_priceA, s.priceA),
      (_quantityA, s.quantityA),
      (_priceB, s.priceB),
      (_quantityB, s.quantityB),
    ]) {
      if (c.text != text) c.text = text;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(supermarketCalculatorProvider.notifier);
    ref.listen(supermarketCalculatorProvider, (_, next) {
      // After the frame: the reset may land mid-build, and editing a
      // controller notifies its EditableText.
      if (_differs(next)) WidgetsBinding.instance.addPostFrameCallback((_) => _mirror());
    });
    // Fields only rebuild when their own inputs/errors change, not per result.
    final (:dimension, :unitA, :unitB) = ref.watch(
      supermarketCalculatorProvider.select((s) => (dimension: s.dimension, unitA: s.unitA, unitB: s.unitB)),
    );
    final errors = ref.watch(
      supermarketCalculatorProvider.select(
        (s) => (
          priceA: s.status.errorFor(CalcField.priceA),
          quantityA: s.status.errorFor(CalcField.quantityA),
          priceB: s.status.errorFor(CalcField.priceB),
          quantityB: s.status.errorFor(CalcField.quantityB),
        ),
      ),
    );
    String? errorText(CalculatorError? e) => e == null ? null : calculatorErrorText(l10n, e);
    final units = MeasureUnit.of(dimension);

    return PinnedResultLayout(
      result: _ShelfResult(exporters: widget.exporters),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          SegmentedButton<MeasureDimension>(
            segments: [
              for (final d in MeasureDimension.values) ButtonSegment(value: d, label: Text(dimensionLabel(l10n, d))),
            ],
            selected: {dimension},
            showSelectedIcon: false,
            onSelectionChanged: (s) => vm.setDimension(s.first),
          ),
          const SizedBox(height: AppSpacing.md),
          _OfferInputs(
            fieldKey: 'calc_a',
            title: l10n.calcProductA,
            price: _priceA,
            quantity: _quantityA,
            unit: unitA,
            units: units,
            priceError: errorText(errors.priceA),
            quantityError: errorText(errors.quantityA),
            quantityFocus: _quantityAFocus,
            nextFocus: _priceBFocus,
            autofocus: true,
            onPrice: vm.setPriceA,
            onQuantity: vm.setQuantityA,
            onUnit: vm.setUnitA,
          ),
          const SizedBox(height: AppSpacing.lg),
          _OfferInputs(
            fieldKey: 'calc_b',
            title: l10n.calcProductB,
            price: _priceB,
            quantity: _quantityB,
            unit: unitB,
            units: units,
            priceError: errorText(errors.priceB),
            quantityError: errorText(errors.quantityB),
            priceFocus: _priceBFocus,
            quantityFocus: _quantityBFocus,
            onPrice: vm.setPriceB,
            onQuantity: vm.setQuantityB,
            onUnit: vm.setUnitB,
          ),
          const SizedBox(height: AppSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              onPressed: () => showInfoSheet(context, title: l10n.calcHowTitle, message: l10n.calcShelfHowBody),
              icon: const Icon(Icons.info_outline_rounded),
              label: Text(l10n.calcHowTitle),
            ),
          ),
        ],
      ),
    );
  }
}

/// Price + pack size (+ unit toggle) for one product.
class _OfferInputs extends StatelessWidget {
  const _OfferInputs({
    required this.fieldKey,
    required this.title,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.units,
    required this.quantityFocus,
    required this.onPrice,
    required this.onQuantity,
    required this.onUnit,
    this.priceError,
    this.quantityError,
    this.priceFocus,
    this.nextFocus,
    this.autofocus = false,
  });

  /// Prefix for the fields' keys (`<fieldKey>_price`, `<fieldKey>_quantity`).
  final String fieldKey;
  final String title;
  final TextEditingController price;
  final TextEditingController quantity;
  final MeasureUnit unit;
  final List<MeasureUnit> units;
  final String? priceError;
  final String? quantityError;
  final FocusNode? priceFocus;
  final FocusNode quantityFocus;

  /// Where "next" goes after the quantity; null on the last product (→ done).
  final FocusNode? nextFocus;
  final bool autofocus;
  final ValueChanged<String> onPrice;
  final ValueChanged<String> onQuantity;
  final ValueChanged<MeasureUnit> onUnit;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final next = nextFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: AppSpacing.sm),
        MoneyField(
          key: ValueKey('${fieldKey}_price'),
          controller: price,
          label: l10n.calcPrice,
          autofocus: autofocus,
          focusNode: priceFocus,
          textInputAction: TextInputAction.next,
          onChanged: onPrice,
          onFieldSubmitted: (_) => quantityFocus.requestFocus(),
          errorText: priceError,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: DecimalInputField(
                key: ValueKey('${fieldKey}_quantity'),
                controller: quantity,
                label: l10n.calcQuantity,
                suffixText: unitLabel(l10n, unit),
                focusNode: quantityFocus,
                textInputAction: next == null ? TextInputAction.done : TextInputAction.next,
                onChanged: onQuantity,
                onFieldSubmitted: (_) => next?.requestFocus(),
                errorText: quantityError,
              ),
            ),
            if (units.length > 1) ...[
              const SizedBox(width: AppSpacing.sm),
              SegmentedButton<MeasureUnit>(
                segments: [for (final u in units) ButtonSegment(value: u, label: Text(unitLabel(l10n, u)))],
                selected: {unit},
                showSelectedIcon: false,
                onSelectionChanged: (s) => onUnit(s.first),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// The pinned result: rebuilds on every keystroke, the fields don't.
class _ShelfResult extends ConsumerWidget {
  const _ShelfResult({required this.exporters});

  final List<CalculationExporterFactory> exporters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(supermarketCalculatorProvider);
    final draft = state.draft;
    return CalculationResultCard<UnitPriceComparison>(
      status: state.status,
      idleMessage: l10n.calcShelfIdle,
      readyBuilder: (context, r) {
        final theme = Theme.of(context);
        final reference = referenceLabel(l10n, r.reference);
        final headline = switch (r.cheaper) {
          ComparedOption.a => l10n.calcShelfWinner(l10n.calcProductA, Formatters.percent(r.savingsFraction), reference),
          ComparedOption.b => l10n.calcShelfWinner(l10n.calcProductB, Formatters.percent(r.savingsFraction), reference),
          ComparedOption.tie => l10n.calcShelfTie(reference),
        };
        final cheaper = r.cheaperOffer;
        // Hide the actions while typing: the keyboard already squeezes the view.
        final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              headline,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: r.cheaper == ComparedOption.tie ? null : AppColors.income,
              ),
            ),
            const SizedBox(height: AppSpacing.xs),
            ResultLine(
              label: '${l10n.calcProductA} · ${quantityLabel(l10n, r.offerA.quantity, r.offerA.unit)}',
              value: '${Formatters.money(r.referencePriceA)} $reference',
              highlight: r.cheaper == ComparedOption.a,
            ),
            ResultLine(
              label: '${l10n.calcProductB} · ${quantityLabel(l10n, r.offerB.quantity, r.offerB.unit)}',
              value: '${Formatters.money(r.referencePriceB)} $reference',
              highlight: r.cheaper == ComparedOption.b,
            ),
            if (cheaper != null && r.savedAmount >= 0.01)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  l10n.calcShelfSaved(
                    Formatters.money(r.savedAmount),
                    quantityLabel(l10n, cheaper.quantity, cheaper.unit),
                  ),
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (draft != null && !keyboardOpen) ExportActions(draft: draft, exporters: exporters),
          ],
        );
      },
    );
  }
}
