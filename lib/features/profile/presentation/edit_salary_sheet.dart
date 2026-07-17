// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/money_field.dart';
import '../data/profile_repository.dart';

/// Opens the sheet to edit the monthly salary. Prefilled with the current value.
Future<void> showEditSalarySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => const _EditSalaryForm(),
  );
}

class _EditSalaryForm extends ConsumerStatefulWidget {
  const _EditSalaryForm();

  @override
  ConsumerState<_EditSalaryForm> createState() => _EditSalaryFormState();
}

class _EditSalaryFormState extends ConsumerState<_EditSalaryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _salary;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final current = ref.read(profileProvider).asData?.value.monthlySalary ?? 0;
    _salary = TextEditingController(
      text: current <= 0
          ? ''
          : current.toStringAsFixed(2).replaceAll('.', ','),
    );
  }

  @override
  void dispose() {
    _salary.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final value = Formatters.parseAmount(_salary.text)!;

    setState(() => _saving = true);
    try {
      await ref.read(profileRepositoryProvider).updateSalary(value);
      ref.invalidate(profileProvider);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StaggeredItem(
              index: 0,
              child: Text(l10n.profileMonthlyIncome,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: AppSpacing.xs),
            StaggeredItem(
              index: 1,
              child: Text(l10n.profileMonthlyIncomeSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant)),
            ),
            const SizedBox(height: AppSpacing.md),
            // No autofocus: let the user tap the field to open the keyboard, so
            // the sheet finishes animating in before the keyboard pushes it up
            // (avoids a brief layout overflow during the entrance).
            StaggeredItem(
              index: 2,
              child: MoneyField(
                controller: _salary,
                label: l10n.profileMonthlyIncome,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 3,
              child: AnimatedPressCard(
                onTap: _saving ? null : _save,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : Text(l10n.commonSave),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
