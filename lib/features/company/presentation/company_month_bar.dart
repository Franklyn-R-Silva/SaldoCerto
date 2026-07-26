// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../transactions/presentation/transactions_controller.dart'
    show selectedMonthProvider;

/// Month selector shared by the company tabs that are scoped to the selected
/// month (Home, Entries). The chevrons carry semantic tooltips for a11y.
class CompanyMonthBar extends ConsumerWidget {
  const CompanyMonthBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final month = ref.watch(selectedMonthProvider);
    final ctrl = ref.read(selectedMonthProvider.notifier);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        IconButton(
          tooltip: l10n.companyPreviousMonth,
          icon: const Icon(Icons.chevron_left_rounded),
          onPressed: ctrl.previous,
        ),
        Text(Formatters.monthYear(month),
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w700)),
        IconButton(
          tooltip: l10n.companyNextMonth,
          icon: const Icon(Icons.chevron_right_rounded),
          onPressed: ctrl.next,
        ),
      ],
    );
  }
}
