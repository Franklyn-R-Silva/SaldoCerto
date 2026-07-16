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
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../domain/recurring_bill.dart';
import 'recurring_controller.dart';

/// Opens the add/edit recurring bill sheet. Pass [existing] to edit.
Future<void> showRecurringFormSheet(BuildContext context,
    {RecurringBill? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => _RecurringForm(existing: existing),
  );
}

class _RecurringForm extends ConsumerStatefulWidget {
  const _RecurringForm({this.existing});
  final RecurringBill? existing;

  @override
  ConsumerState<_RecurringForm> createState() => _RecurringFormState();
}

class _RecurringFormState extends ConsumerState<_RecurringForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _amount;
  late int _dueDay;
  String? _categoryId;

  /// Category ids currently available (refreshed each build), so a category
  /// deleted after this bill was created can't crash the dropdown or be saved
  /// as a dangling foreign key.
  Set<String> _validCategoryIds = const {};
  late String _type; // 'expense' | 'income'
  bool _isPeriod = false;
  late DateTime _startMonth;
  int _months = 12;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _amount = TextEditingController(
        text: e == null
            ? ''
            : e.amount.toStringAsFixed(2).replaceAll('.', ','));
    _dueDay = e?.dueDay ?? 5;
    _categoryId = e?.categoryId;
    _type = e?.type ?? 'expense';
    _isPeriod = e?.isPeriod ?? false;
    final now = DateTime.now();
    _startMonth = e?.startMonth ?? DateTime(now.year, now.month, 1);
    _months = e?.totalMonths ?? 12;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  DateTime get _endMonth =>
      DateTime(_startMonth.year, _startMonth.month + _months - 1, 1);

  Future<void> _pickStartMonth() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _startMonth,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5, 12),
      locale: const Locale('pt', 'BR'),
      helpText: AppLocalizations.of(context).recurringStartMonthHelp,
    );
    if (picked != null && mounted) {
      setState(() => _startMonth = DateTime(picked.year, picked.month, 1));
    }
  }

  RecurringBill _buildBill({bool? activeOverride}) {
    return RecurringBill(
      id: widget.existing?.id ?? '',
      categoryId:
          _validCategoryIds.contains(_categoryId) ? _categoryId : null,
      name: _name.text.trim(),
      amount: Formatters.parseAmount(_amount.text)!,
      dueDay: _dueDay,
      active: activeOverride ?? (widget.existing?.active ?? true),
      type: _type,
      startMonth: _isPeriod ? _startMonth : null,
      totalMonths: _isPeriod ? _months : null,
    );
  }

  Future<void> _persist({bool? activeOverride}) async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    try {
      final controller = ref.read(recurringControllerProvider.notifier);
      final bill = _buildBill(activeOverride: activeOverride);
      if (_isEdit) {
        await controller.edit(bill);
      } else {
        await controller.add(bill);
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.recurringDeleteTitle),
        content: Text(l10n.recurringDeleteConfirm(widget.existing!.name)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(ctx).colorScheme.error,
                foregroundColor: Theme.of(ctx).colorScheme.onError,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.commonDelete)),
        ],
      ),
    );
    if (ok != true) return;

    setState(() => _saving = true);
    try {
      await ref
          .read(recurringControllerProvider.notifier)
          .remove(widget.existing!.id);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesControllerProvider).asData?.value ??
        const <Category>[];
    _validCategoryIds = {for (final c in categories) c.id};
    final safeCategoryId =
        _validCategoryIds.contains(_categoryId) ? _categoryId : null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final isPaused = _isEdit && !(widget.existing!.active);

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
              child: Text(_isEdit ? l10n.recurringEditTitle : l10n.recurringNewTitle,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700)),
            ),
            const SizedBox(height: AppSpacing.md),
            // Expense (outflow) vs recurring income (inflow).
            StaggeredItem(
              index: 1,
              child: SegmentedButton<String>(
                segments: [
                  ButtonSegment(
                      value: 'expense',
                      icon: const Icon(Icons.south_west_rounded),
                      label: Text(l10n.recurringTypeExpense)),
                  ButtonSegment(
                      value: 'income',
                      icon: const Icon(Icons.north_east_rounded),
                      label: Text(l10n.recurringTypeIncome)),
                ],
                selected: {_type},
                onSelectionChanged: (s) => setState(() => _type = s.first),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 2,
              child: TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                    labelText: l10n.recurringNameLabel,
                    hintText: l10n.recurringNameHint),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.recurringNameRequired
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(index: 3, child: MoneyField(controller: _amount)),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 4,
              child: DropdownButtonFormField<int>(
                initialValue: _dueDay,
                decoration:
                    InputDecoration(labelText: l10n.recurringDueDayLabel),
                items: [
                  for (var d = 1; d <= 31; d++)
                    DropdownMenuItem(value: d, child: Text(l10n.recurringDayOption(d))),
                ],
                onChanged: (v) => setState(() => _dueDay = v ?? _dueDay),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 5,
              child: DropdownButtonFormField<String?>(
                initialValue: safeCategoryId,
                decoration:
                    InputDecoration(labelText: l10n.recurringCategoryLabel),
                items: [
                  DropdownMenuItem(value: null, child: Text(l10n.recurringNoCategory)),
                  for (final c in categories)
                    DropdownMenuItem(
                      value: c.id,
                      child: Row(
                        children: [
                          Icon(CategoryIcons.resolve(c.iconKey),
                              size: 20, color: Color(c.colorValue)),
                          const SizedBox(width: AppSpacing.sm),
                          Text(c.name),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _categoryId = v),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            // Type: permanent vs period.
            StaggeredItem(
              index: 6,
              child: SegmentedButton<bool>(
                segments: [
                  ButtonSegment(
                      value: false,
                      icon: const Icon(Icons.all_inclusive),
                      label: Text(l10n.recurringTypePermanent)),
                  ButtonSegment(
                      value: true,
                      icon: const Icon(Icons.event_repeat),
                      label: Text(l10n.recurringTypePeriod)),
                ],
                selected: {_isPeriod},
                onSelectionChanged: (s) => setState(() => _isPeriod = s.first),
              ),
            ),
            if (_isPeriod) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: _pickStartMonth,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(l10n
                    .recurringStartMonthButton(Formatters.monthYear(_startMonth))),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  alignment: Alignment.centerLeft,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                initialValue: _months,
                decoration:
                    InputDecoration(labelText: l10n.recurringMonthsCountLabel),
                items: [
                  for (var n = 2; n <= 60; n++)
                    DropdownMenuItem(value: n, child: Text(l10n.recurringMonthsOption(n))),
                ],
                onChanged: (v) => setState(() => _months = v ?? _months),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                  l10n.recurringActiveUntil(
                      Formatters.monthYear(_endMonth), _months),
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
            ],
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 7,
              child: AnimatedPressCard(
                onTap: _saving ? null : () => _persist(),
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: FilledButton(
                  onPressed: _saving ? null : () => _persist(),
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
                      : Text(_isEdit ? l10n.commonSave : l10n.recurringAdd),
                ),
              ),
            ),
            if (_isEdit) ...[
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving
                          ? null
                          : () => _persist(activeOverride: isPaused),
                      icon: Icon(isPaused
                          ? Icons.play_arrow_outlined
                          : Icons.pause_outlined),
                      label: Text(isPaused ? l10n.recurringResume : l10n.recurringPause),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _saving ? null : _delete,
                      icon: const Icon(Icons.delete_outline),
                      label: Text(l10n.commonDelete),
                      style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.expense),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
