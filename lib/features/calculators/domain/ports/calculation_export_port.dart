// Project imports:
import 'package:saldocerto/features/calculators/domain/models/calculation_draft.dart';

/// The features a calculator result can be sent to.
enum CalculationTarget {
  /// A new expense in Lançamentos (adapter: `ExpenseSheetExportAdapter`).
  expense,

  /// A shopping-list item — reserved for the future Lista de Compras feature;
  /// no adapter registers it yet.
  shoppingList,
}

/// Outbound port: dispatch a calculator result to another SaldoCerto feature.
///
/// The calculators never import the target features — each target is an
/// adapter implementing this interface, and the screen (the UI composition
/// root) decides which adapters are offered. Adding "Lista de Compras" later is
/// one new adapter plus one line in that list.
abstract interface class CalculationExportPort {
  CalculationTarget get target;

  /// Hands [draft] to the target feature. Completes when the target's flow is
  /// dismissed; it does not report whether the user confirmed, because the
  /// target owns that decision (e.g. the expense form can be cancelled).
  Future<void> export(CalculationDraft draft);
}
