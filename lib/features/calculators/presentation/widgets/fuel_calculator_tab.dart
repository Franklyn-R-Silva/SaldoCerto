// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/widgets/info_hint.dart';
import 'package:saldocerto/core/widgets/money_field.dart';
import 'package:saldocerto/features/calculators/application/fuel_calculator_controller.dart';
import 'package:saldocerto/features/calculators/application/vehicle_profile_controller.dart';
import 'package:saldocerto/features/calculators/domain/models/calculator_error.dart';
import 'package:saldocerto/features/calculators/domain/models/fuel_comparison.dart';
import 'package:saldocerto/features/calculators/domain/models/vehicle_profile.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/calculation_result_card.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/calculator_labels.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/decimal_input_field.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/export_actions.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// "Combustível": ethanol × gasoline (70% rule or the car's real km/l) and
/// regular × premium (price gap per liter and per full tank).
///
/// The car's mileage and tank size come pre-filled from the saved vehicle
/// profile — the one real loading state of the calculators — and every edit
/// to them is remembered for the next visit to the pump.
class FuelCalculatorTab extends ConsumerStatefulWidget {
  const FuelCalculatorTab({super.key, required this.exporters});

  final List<CalculationExporterFactory> exporters;

  @override
  ConsumerState<FuelCalculatorTab> createState() => _FuelCalculatorTabState();
}

class _FuelCalculatorTabState extends ConsumerState<FuelCalculatorTab> with AutomaticKeepAliveClientMixin {
  late final TextEditingController _ethanol;
  late final TextEditingController _gasoline;
  late final TextEditingController _ethanolKm;
  late final TextEditingController _gasolineKm;
  late final TextEditingController _regular;
  late final TextEditingController _premium;
  late final TextEditingController _tank;
  final _gasolineFocus = FocusNode();
  final _ethanolKmFocus = FocusNode();
  final _gasolineKmFocus = FocusNode();
  final _premiumFocus = FocusNode();
  final _tankFocus = FocusNode();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    final s = ref.read(fuelCalculatorProvider);
    _ethanol = TextEditingController(text: s.ethanolPrice);
    _gasoline = TextEditingController(text: s.gasolinePrice);
    _ethanolKm = TextEditingController(text: s.ethanolKmPerLiter);
    _gasolineKm = TextEditingController(text: s.gasolineKmPerLiter);
    _regular = TextEditingController(text: s.regularPrice);
    _premium = TextEditingController(text: s.premiumPrice);
    _tank = TextEditingController(text: s.tankLiters);
    // After the first frame: applying the profile updates a provider, which
    // Riverpod forbids while the widget tree is building (initState is).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.listenManual<AsyncValue<VehicleProfile>>(
        vehicleProfileProvider,
        (_, next) => _applyProfile(next),
        fireImmediately: true,
      );
    });
  }

  @override
  void dispose() {
    for (final c in [_ethanol, _gasoline, _ethanolKm, _gasolineKm, _regular, _premium, _tank]) {
      c.dispose();
    }
    for (final f in [_gasolineFocus, _ethanolKmFocus, _gasolineKmFocus, _premiumFocus, _tankFocus]) {
      f.dispose();
    }
    super.dispose();
  }

  /// Pre-fills once the saved profile is known. A failed read counts as "no
  /// saved car" so the calculator never waits on it.
  void _applyProfile(AsyncValue<VehicleProfile> value) {
    if (value is AsyncLoading) return;
    // The filled-in values reach the fields through the ViewModel mirror below.
    ref.read(fuelCalculatorProvider.notifier).applyVehicleProfile(value.asData?.value ?? VehicleProfile.empty);
  }

  List<(TextEditingController, String)> _pairs(FuelCalculatorState s) => [
    (_ethanol, s.ethanolPrice),
    (_gasoline, s.gasolinePrice),
    (_ethanolKm, s.ethanolKmPerLiter),
    (_gasolineKm, s.gasolineKmPerLiter),
    (_regular, s.regularPrice),
    (_premium, s.premiumPrice),
    (_tank, s.tankLiters),
  ];

  /// Writes the ViewModel's text back into the fields: the profile pre-fill,
  /// or a blank state after an account switch. Never differs while typing —
  /// onChanged already made both equal — so this only runs on external changes.
  void _mirror() {
    if (!mounted) return;
    for (final (c, text) in _pairs(ref.read(fuelCalculatorProvider))) {
      if (c.text != text) c.text = text;
    }
  }

  /// Remembers the car data as typed. Skipped until the saved profile was
  /// applied, so an early keystroke can't overwrite it with blanks.
  void _persistProfile() {
    final s = ref.read(fuelCalculatorProvider);
    if (!s.vehicleProfileApplied) return;
    unawaited(ref.read(vehicleProfileProvider.notifier).save(s.vehicleProfile));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final vm = ref.read(fuelCalculatorProvider.notifier);
    ref.listen(fuelCalculatorProvider, (_, next) {
      // After the frame: the change may land mid-build, and editing a
      // controller notifies its EditableText.
      if (_pairs(next).any((p) => p.$1.text != p.$2)) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _mirror());
      }
    });
    final (:mode, :custom) = ref.watch(
      fuelCalculatorProvider.select((s) => (mode: s.mode, custom: s.useCustomEfficiency)),
    );
    final errors = ref.watch(
      fuelCalculatorProvider.select(
        (s) => (
          ethanol: s.errorFor(CalcField.ethanolPrice),
          gasoline: s.errorFor(CalcField.gasolinePrice),
          ethanolKm: s.errorFor(CalcField.ethanolKmPerLiter),
          gasolineKm: s.errorFor(CalcField.gasolineKmPerLiter),
          regular: s.errorFor(CalcField.regularPrice),
          premium: s.errorFor(CalcField.premiumPrice),
          tank: s.errorFor(CalcField.tankLiters),
        ),
      ),
    );
    final profileLoading = ref.watch(vehicleProfileProvider.select((v) => v is AsyncLoading));
    String? errorText(CalculatorError? e) => e == null ? null : calculatorErrorText(l10n, e);

    final fields = switch (mode) {
      FuelCalculatorMode.ethanolGasoline => [
        MoneyField(
          key: const ValueKey('calc_ethanol'),
          controller: _ethanol,
          label: l10n.calcEthanolPrice,
          autofocus: true,
          textInputAction: TextInputAction.next,
          onChanged: vm.setEthanolPrice,
          onFieldSubmitted: (_) => _gasolineFocus.requestFocus(),
          errorText: errorText(errors.ethanol),
        ),
        const SizedBox(height: AppSpacing.sm),
        MoneyField(
          key: const ValueKey('calc_gasoline'),
          controller: _gasoline,
          label: l10n.calcGasolinePrice,
          focusNode: _gasolineFocus,
          textInputAction: custom ? TextInputAction.next : TextInputAction.done,
          onChanged: vm.setGasolinePrice,
          onFieldSubmitted: (_) {
            if (custom) _ethanolKmFocus.requestFocus();
          },
          errorText: errorText(errors.gasoline),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l10n.calcUseMyCar),
          subtitle: Text(l10n.calcUseMyCarHint),
          value: custom,
          onChanged: vm.setUseCustomEfficiency,
        ),
        if (custom) ...[
          // The one real loading state: the saved mileage is still being read.
          if (profileLoading) const LinearProgressIndicator(minHeight: 2),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: DecimalInputField(
                  key: const ValueKey('calc_ethanol_km'),
                  controller: _ethanolKm,
                  label: l10n.calcEthanolKmPerLiter,
                  focusNode: _ethanolKmFocus,
                  textInputAction: TextInputAction.next,
                  onChanged: (v) {
                    vm.setEthanolKmPerLiter(v);
                    _persistProfile();
                  },
                  onFieldSubmitted: (_) => _gasolineKmFocus.requestFocus(),
                  errorText: errorText(errors.ethanolKm),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: DecimalInputField(
                  key: const ValueKey('calc_gasoline_km'),
                  controller: _gasolineKm,
                  label: l10n.calcGasolineKmPerLiter,
                  focusNode: _gasolineKmFocus,
                  textInputAction: TextInputAction.done,
                  onChanged: (v) {
                    vm.setGasolineKmPerLiter(v);
                    _persistProfile();
                  },
                  errorText: errorText(errors.gasolineKm),
                ),
              ),
            ],
          ),
        ],
        _HowButton(body: l10n.calcFuelHowBody),
      ],
      FuelCalculatorMode.fuelGrades => [
        MoneyField(
          key: const ValueKey('calc_regular'),
          controller: _regular,
          label: l10n.calcRegularPrice,
          autofocus: true,
          textInputAction: TextInputAction.next,
          onChanged: vm.setRegularPrice,
          onFieldSubmitted: (_) => _premiumFocus.requestFocus(),
          errorText: errorText(errors.regular),
        ),
        const SizedBox(height: AppSpacing.sm),
        MoneyField(
          key: const ValueKey('calc_premium'),
          controller: _premium,
          label: l10n.calcPremiumPrice,
          focusNode: _premiumFocus,
          textInputAction: TextInputAction.next,
          onChanged: vm.setPremiumPrice,
          onFieldSubmitted: (_) => _tankFocus.requestFocus(),
          errorText: errorText(errors.premium),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (profileLoading) const LinearProgressIndicator(minHeight: 2),
        DecimalInputField(
          key: const ValueKey('calc_tank'),
          controller: _tank,
          label: l10n.calcTankLiters,
          suffixText: l10n.calcUnitLiter,
          helperText: l10n.calcTankHint,
          focusNode: _tankFocus,
          textInputAction: TextInputAction.done,
          onChanged: (v) {
            vm.setTankLiters(v);
            _persistProfile();
          },
          errorText: errorText(errors.tank),
        ),
        const SizedBox(height: AppSpacing.sm),
        _HowButton(body: l10n.calcGradesHowBody),
      ],
    };

    return PinnedResultLayout(
      header: SizedBox(
        width: double.infinity,
        child: SegmentedButton<FuelCalculatorMode>(
          segments: [
            ButtonSegment(value: FuelCalculatorMode.ethanolGasoline, label: Text(l10n.calcFuelModeEthanol)),
            ButtonSegment(value: FuelCalculatorMode.fuelGrades, label: Text(l10n.calcFuelModeGrades)),
          ],
          selected: {mode},
          showSelectedIcon: false,
          onSelectionChanged: (s) => vm.setMode(s.first),
        ),
      ),
      result: _FuelResult(exporters: widget.exporters),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: fields,
      ),
    );
  }
}

class _HowButton extends StatelessWidget {
  const _HowButton({required this.body});

  final String body;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Align(
      alignment: Alignment.centerLeft,
      child: TextButton.icon(
        onPressed: () => showInfoSheet(context, title: l10n.calcHowTitle, message: body),
        icon: const Icon(Icons.info_outline_rounded),
        label: Text(l10n.calcHowTitle),
      ),
    );
  }
}

/// The pinned result of the active mode.
class _FuelResult extends ConsumerWidget {
  const _FuelResult({required this.exporters});

  final List<CalculationExporterFactory> exporters;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(fuelCalculatorProvider);
    final draft = state.draft;
    // Hide the actions while typing: the keyboard already squeezes the view.
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final actions = draft != null && !keyboardOpen ? ExportActions(draft: draft, exporters: exporters) : null;

    return switch (state.mode) {
      FuelCalculatorMode.ethanolGasoline => CalculationResultCard<EthanolGasolineResult>(
        status: state.ethanolStatus,
        idleMessage: l10n.calcFuelIdle,
        readyBuilder: (context, r) => _EthanolAnswer(result: r, actions: actions),
      ),
      FuelCalculatorMode.fuelGrades => CalculationResultCard<FuelGradeResult>(
        status: state.gradeStatus,
        idleMessage: l10n.calcGradesIdle,
        readyBuilder: (context, r) => _GradesAnswer(result: r, actions: actions),
      ),
    };
  }
}

class _EthanolAnswer extends StatelessWidget {
  const _EthanolAnswer({required this.result, this.actions});

  final EthanolGasolineResult result;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = result;
    final percent = Formatters.percent(r.savingsFraction);
    final (headline, color) = switch (r.choice) {
      FuelChoice.ethanol => (l10n.calcFuelGoEthanol, AppColors.income),
      FuelChoice.gasoline => (l10n.calcFuelGoGasoline, AppColors.income),
      FuelChoice.either => (l10n.calcFuelEither, null),
    };
    final detailStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          headline,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(r.choice == FuelChoice.either ? l10n.calcFuelEitherBody(percent) : l10n.calcFuelSavings(percent)),
        const SizedBox(height: AppSpacing.xs),
        Text(
          l10n.calcFuelRatio(Formatters.percent(r.priceRatio), Formatters.percent(r.parityThreshold)),
          style: detailStyle,
        ),
        if ((r.ethanolCostPerKm, r.gasolineCostPerKm) case (final e?, final g?))
          Text(l10n.calcFuelCostPerKm(Formatters.money(e), Formatters.money(g)), style: detailStyle),
        if (r.efficiencyLooksSwapped)
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: Row(
              children: [
                const Icon(Icons.warning_amber_rounded, size: 18, color: AppColors.warning),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    l10n.calcFuelSwappedWarning,
                    style: theme.textTheme.bodySmall?.copyWith(color: AppColors.warning),
                  ),
                ),
              ],
            ),
          ),
        ?actions,
      ],
    );
  }
}

class _GradesAnswer extends StatelessWidget {
  const _GradesAnswer({required this.result, this.actions});

  final FuelGradeResult result;
  final Widget? actions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final r = result;
    final percent = Formatters.percent(r.diffFraction);
    final (headline, color) = switch (r.cheaper) {
      GradeChoice.regular => (l10n.calcGradesPremiumMore(percent), null),
      GradeChoice.premium => (l10n.calcGradesPremiumLess(percent), AppColors.income),
      GradeChoice.tie => (l10n.calcGradesTie, null),
    };
    final detailStyle = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          headline,
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600, color: color),
        ),
        if (r.cheaper != GradeChoice.tie) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(l10n.calcGradesPerLiter(Formatters.money(r.diffPerLiter))),
        ],
        if ((r.tankLiters, r.extraToFillTank, r.fullTankRegular, r.fullTankPremium) case (
          final liters?,
          final extra?,
          final regular?,
          final premium?,
        )) ...[
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.calcGradesTank(Formatters.decimal(liters), Formatters.money(extra)),
            style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          Text(l10n.calcGradesTankTotals(Formatters.money(regular), Formatters.money(premium)), style: detailStyle),
        ],
        ?actions,
      ],
    );
  }
}
