// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/calculators/domain/models/calculation_draft.dart';
import 'package:saldocerto/features/calculators/domain/ports/calculation_export_port.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/features/transactions/domain/models/tx_template.dart';
import 'package:saldocerto/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Export adapter for "Despesas": opens the regular add-transaction sheet
/// pre-filled from the draft, so the user picks category/account and confirms
/// with every validation of the manual flow (same pattern as the assistant's
/// "edit draft"). The only file of the calculators that knows `transactions`.
class ExpenseSheetExportAdapter implements CalculationExportPort {
  const ExpenseSheetExportAdapter(this._context);

  final BuildContext _context;

  @override
  CalculationTarget get target => CalculationTarget.expense;

  @override
  Future<void> export(CalculationDraft draft) {
    final description = expenseDescriptionFor(AppLocalizations.of(_context), draft);
    return showAddTransactionSheet(
      _context,
      template: TxTemplate(
        id: 'draft',
        label: description,
        type: TxType.expense,
        // Cents only: 3,20 × 50 L must not reach the form as 160.00000000001.
        amount: (draft.amount * 100).round() / 100,
        description: description,
      ),
    );
  }
}

/// The expense description for [draft]: what was bought, plus the savings
/// when there is one worth mentioning ("Compra no mercado · economia de R$ 0,50").
@visibleForTesting
String expenseDescriptionFor(AppLocalizations l10n, CalculationDraft draft) {
  final base = switch (draft) {
    ShelfPurchaseDraft() => l10n.calcExpenseShelf,
    FuelPurchaseDraft(:final fuel) => l10n.calcExpenseFuel(switch (fuel) {
      FuelKind.ethanol => l10n.calcFuelEthanol,
      FuelKind.gasoline => l10n.calcFuelGasoline,
      FuelKind.regularGasoline => l10n.calcFuelRegular,
      FuelKind.premiumGasoline => l10n.calcFuelPremium,
    }),
  };
  final saved = draft.savedAmount;
  if (saved == null || saved < 0.01) return base;
  return l10n.calcExpenseSaved(base, Formatters.money(saved));
}
