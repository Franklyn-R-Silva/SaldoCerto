// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/features/calculators/domain/models/calculation_draft.dart';
import 'package:saldocerto/features/calculators/domain/ports/calculation_export_port.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Builds an export adapter for the current [BuildContext] (adapters that open
/// another feature's UI, like the expense sheet, need one).
typedef CalculationExporterFactory = CalculationExportPort Function(BuildContext context);

/// One button per registered export target ("Registrar como despesa", later
/// "Adicionar à lista de compras"), sending [draft] through its port. Renders
/// nothing when no target is registered.
class ExportActions extends StatelessWidget {
  const ExportActions({super.key, required this.draft, required this.exporters});

  final CalculationDraft draft;
  final List<CalculationExporterFactory> exporters;

  @override
  Widget build(BuildContext context) {
    if (exporters.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md),
      child: Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: [
          for (final create in exporters)
            Builder(
              builder: (context) {
                final port = create(context);
                final (icon, label) = switch (port.target) {
                  CalculationTarget.expense => (Icons.receipt_long_outlined, l10n.calcExportExpense),
                  CalculationTarget.shoppingList => (Icons.playlist_add_rounded, l10n.calcExportShoppingList),
                };
                return FilledButton.tonalIcon(
                  onPressed: () => unawaited(port.export(draft)),
                  icon: Icon(icon),
                  label: Text(label),
                );
              },
            ),
        ],
      ),
    );
  }
}
