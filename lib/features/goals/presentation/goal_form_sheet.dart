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
import '../domain/goal_pace.dart';
import '../domain/savings_goal.dart';
import 'goals_controller.dart';

/// Add/edit goal sheet. Pass [existing] to edit.
Future<void> showGoalFormSheet(BuildContext context, {SavingsGoal? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => _GoalForm(existing: existing),
  );
}

/// Sheet to add money to a goal.
Future<void> showDepositSheet(BuildContext context, SavingsGoal goal) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => _DepositForm(goal: goal),
  );
}

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm({this.existing});
  final SavingsGoal? existing;

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _target;
  DateTime? _targetDate;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.existing?.name ?? '');
    final t = widget.existing?.targetAmount ?? 0;
    _target = TextEditingController(
        text: t <= 0 ? '' : t.toStringAsFixed(2).replaceAll('.', ','));
    _targetDate = widget.existing?.targetDate;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _targetDate ?? DateTime(now.year, now.month + 6, now.day),
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 20),
    );
    if (picked != null && mounted) setState(() => _targetDate = picked);
  }

  @override
  void dispose() {
    _name.dispose();
    _target.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final target = Formatters.parseAmount(_target.text)!;

    setState(() => _saving = true);
    try {
      final controller = ref.read(goalsControllerProvider.notifier);
      if (_isEdit) {
        await controller.edit(widget.existing!.copyWith(
          name: _name.text.trim(),
          targetAmount: target,
          targetDate: _targetDate, // may be null → clears the deadline
        ));
      } else {
        await controller.add(SavingsGoal(
          id: '',
          name: _name.text.trim(),
          targetAmount: target,
          savedAmount: 0,
          targetDate: _targetDate,
        ));
      }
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
              child: Text(_isEdit ? l10n.goalsEditGoal : l10n.goalsNewGoal,
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 1,
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    labelText: l10n.goalsNameLabel,
                    hintText: l10n.goalsNameHint),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.goalsNameRequired
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 2,
              child: MoneyField(controller: _target, label: l10n.goalsTargetLabel),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 3,
              child: OutlinedButton.icon(
                onPressed: _pickDate,
                icon: const Icon(Icons.event_outlined),
                label: Text(
                  _targetDate == null
                      ? l10n.goalsTargetDateOptional
                      : l10n.goalsTargetDateSet(Formatters.date(_targetDate!)),
                ),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  alignment: Alignment.centerLeft,
                  shape:
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                ),
              ),
            ),
            if (_targetDate != null)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => setState(() => _targetDate = null),
                  icon: const Icon(Icons.close_rounded, size: 16),
                  label: Text(l10n.goalsClearTargetDate),
                ),
              ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 4,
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
                      : Text(_isEdit ? l10n.commonSave : l10n.goalsCreateGoal),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DepositForm extends ConsumerStatefulWidget {
  const _DepositForm({required this.goal});
  final SavingsGoal goal;

  @override
  ConsumerState<_DepositForm> createState() => _DepositFormState();
}

class _DepositFormState extends ConsumerState<_DepositForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    // Prefill with the suggested monthly deposit when the goal has a deadline,
    // so hitting a target date is one tap away.
    final date = widget.goal.targetDate;
    var initial = '';
    if (date != null) {
      final suggested = suggestedMonthlyDeposit(
        remaining: widget.goal.remaining,
        target: date,
        now: DateTime.now(),
      );
      if (suggested > 0) {
        initial = suggested.toStringAsFixed(2).replaceAll('.', ',');
      }
    }
    _amount = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = Formatters.parseAmount(_amount.text)!;

    setState(() => _saving = true);
    try {
      await ref
          .read(goalsControllerProvider.notifier)
          .deposit(widget.goal, amount);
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
              child: Text(l10n.goalsDepositTitle(widget.goal.name),
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 1,
              child: MoneyField(controller: _amount, autofocus: true),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 2,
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
                      : Text(l10n.goalsDeposit),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
