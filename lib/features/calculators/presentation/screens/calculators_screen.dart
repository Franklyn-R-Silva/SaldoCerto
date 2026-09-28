// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/features/calculators/presentation/adapters/expense_sheet_export_adapter.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/export_actions.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/fuel_calculator_tab.dart';
import 'package:saldocerto/features/calculators/presentation/widgets/supermarket_calculator_tab.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// "Calculadoras": quick-decision tools (supermarket unit price, fuel) that
/// work fully offline and open straight into typing.
///
/// Also the UI composition root of the feature: [exporters] lists the targets
/// a result can be sent to. Adding "Lista de Compras" later is one more
/// adapter in the default list; tests pass an empty list to hide the actions.
class CalculatorsScreen extends StatelessWidget {
  const CalculatorsScreen({super.key, this.exporters = const [ExpenseSheetExportAdapter.new]});

  final List<CalculationExporterFactory> exporters;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.calcTitle),
          bottom: TabBar(
            tabs: [
              Tab(icon: const Icon(Icons.shopping_cart_outlined), text: l10n.calcTabShelf),
              Tab(icon: const Icon(Icons.local_gas_station_outlined), text: l10n.calcTabFuel),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SupermarketCalculatorTab(exporters: exporters),
            FuelCalculatorTab(exporters: exporters),
          ],
        ),
      ),
    );
  }
}
