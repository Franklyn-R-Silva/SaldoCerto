// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:intl/intl.dart';

// Project imports:
import '../../app/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'app_bottom_sheet.dart';

/// Opens a bottom sheet to pick a specific month + year and returns the chosen
/// month (normalized to the 1st), or `null` if dismissed.
Future<DateTime?> showMonthYearPicker(
  BuildContext context, {
  required DateTime initial,
}) {
  return showAppSheet<DateTime>(
    context,
    builder: (_) => _MonthYearPickerSheet(initial: initial),
  );
}

class _MonthYearPickerSheet extends StatefulWidget {
  const _MonthYearPickerSheet({required this.initial});

  final DateTime initial;

  @override
  State<_MonthYearPickerSheet> createState() => _MonthYearPickerSheetState();
}

class _MonthYearPickerSheetState extends State<_MonthYearPickerSheet> {
  late int _year = widget.initial.year;

  // Month labels stay in pt_BR to match the rest of the app's date formatting
  // (Formatters.monthYear also uses pt_BR regardless of UI language).
  static final DateFormat _monthLabel = DateFormat('MMM', 'pt_BR');

  String _label(int month) {
    final raw = _monthLabel.format(DateTime(2000, month));
    return raw.isEmpty ? raw : raw[0].toUpperCase() + raw.substring(1);
  }

  void _select(int month) =>
      Navigator.of(context).pop(DateTime(_year, month, 1));

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final now = DateTime.now();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          0,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              l10n.monthPickerTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            // Year stepper.
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  onPressed: () => setState(() => _year--),
                  icon: const Icon(Icons.chevron_left_rounded),
                  tooltip: '${_year - 1}',
                ),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                  child: Text(
                    '$_year',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                IconButton(
                  onPressed: () => setState(() => _year++),
                  icon: const Icon(Icons.chevron_right_rounded),
                  tooltip: '${_year + 1}',
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            // 12-month grid (4 columns).
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 1.9,
              children: [
                for (var m = 1; m <= 12; m++)
                  _MonthCell(
                    label: _label(m),
                    selected:
                        _year == widget.initial.year && m == widget.initial.month,
                    isCurrent: _year == now.year && m == now.month,
                    onTap: () => _select(m),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // Quick jump to the current month.
            TextButton.icon(
              onPressed: () => Navigator.of(context).pop(
                DateTime(now.year, now.month, 1),
              ),
              icon: const Icon(Icons.today_rounded, size: 20),
              label: Text(l10n.monthPickerThisMonth),
              style: TextButton.styleFrom(foregroundColor: scheme.primary),
            ),
          ],
        ),
      ),
    );
  }
}

class _MonthCell extends StatelessWidget {
  const _MonthCell({
    required this.label,
    required this.selected,
    required this.isCurrent,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final bool isCurrent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final Color bg = selected
        ? scheme.primary
        : scheme.surfaceContainerHighest.withValues(alpha: 0.5);
    final Color fg = selected ? scheme.onPrimary : scheme.onSurface;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(AppRadii.sm),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadii.sm),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadii.sm),
            border: !selected && isCurrent
                ? Border.all(color: scheme.primary, width: 1.5)
                : null,
          ),
          child: Text(
            label,
            style: TextStyle(
              color: fg,
              fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
