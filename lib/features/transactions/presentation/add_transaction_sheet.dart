// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/money_field.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../domain/transaction.dart';
import 'transactions_controller.dart';

/// Opens the transaction sheet. Pass [existing] to edit instead of add.
///
/// When editing one parcel of an installment purchase, first asks whether to
/// edit just that parcel or the whole plan (which re-splits the total).
Future<void> showAddTransactionSheet(BuildContext context, {Tx? existing}) async {
  var editWholePlan = false;
  if (existing != null && existing.isInstallment) {
    final l10n = AppLocalizations.of(context);
    final choice = await showDialog<_EditScope>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(l10n.txInstallmentEditTitle),
        content: Text(
            l10n.txInstallmentEditBody(existing.installmentTotal ?? 0)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(l10n.commonCancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, _EditScope.one),
              child: Text(l10n.txEditScopeOne)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, _EditScope.all),
              child: Text(l10n.txEditScopeAll)),
        ],
      ),
    );
    if (choice == null) return; // cancelled
    editWholePlan = choice == _EditScope.all;
  }
  if (!context.mounted) return;

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) =>
        _AddTransactionForm(existing: existing, editWholePlan: editWholePlan),
  );
}

enum _EditScope { one, all }

class _AddTransactionForm extends ConsumerStatefulWidget {
  const _AddTransactionForm({this.existing, this.editWholePlan = false});
  final Tx? existing;

  /// When true, editing rebuilds the whole installment plan (re-splits the
  /// total across the parcels) instead of touching a single row.
  final bool editWholePlan;

  @override
  ConsumerState<_AddTransactionForm> createState() =>
      _AddTransactionFormState();
}

class _AddTransactionFormState extends ConsumerState<_AddTransactionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _description;
  late TxType _type;
  String? _categoryId;
  String? _accountId;
  late DateTime _date;
  int _installments = 1;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;
  bool get _editPlan => widget.editWholePlan;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    // In whole-plan edit mode the amount field holds the TOTAL (parcel × count)
    // so the user re-splits the purchase value; otherwise it's the row's amount.
    final initialAmount = e == null
        ? ''
        : (_editPlan
                ? e.amount * (e.installmentTotal ?? 1)
                : e.amount)
            .toStringAsFixed(2)
            .replaceAll('.', ',');
    _amount = TextEditingController(text: initialAmount);
    _description = TextEditingController(text: e?.description ?? '');
    _type = e?.type ?? TxType.expense;
    _categoryId = e?.categoryId;
    _accountId = e?.accountId;
    _date = e?.occurredOn ?? DateTime.now();
    if (_editPlan) _installments = e?.installmentTotal ?? 1;
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = Formatters.parseAmount(_amount.text);
    if (amount == null || amount <= 0) {
      showErrorSnackBar(context, AppLocalizations.of(context).txAmountPositive);
      return;
    }
    setState(() => _saving = true);
    try {
      final controller = ref.read(transactionsControllerProvider.notifier);
      if (_editPlan) {
        await controller.replaceInstallmentGroup(
          oldGroupId: widget.existing!.installmentGroup!,
          categoryId: _categoryId,
          totalAmount: amount,
          description: _description.text.trim(),
          count: _installments,
          accountId: _accountId,
        );
      } else if (_isEdit) {
        await controller.edit(
          id: widget.existing!.id,
          categoryId: _type == TxType.expense ? _categoryId : null,
          amount: amount,
          description: _description.text.trim(),
          occurredOn: _date,
          type: _type,
          accountId: _accountId,
        );
      } else if (_type == TxType.expense && _installments > 1) {
        await controller.addInstallments(
          categoryId: _categoryId,
          totalAmount: amount,
          description: _description.text.trim(),
          firstDate: _date,
          count: _installments,
          accountId: _accountId,
        );
      } else {
        await controller.add(
          categoryId: _type == TxType.expense ? _categoryId : null,
          amount: amount,
          description: _description.text.trim(),
          occurredOn: _date,
          type: _type,
          accountId: _accountId,
        );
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
    final categories =
        ref.watch(categoriesControllerProvider).asData?.value ?? const <Category>[];
    final accounts =
        ref.watch(accountsControllerProvider).asData?.value ?? const <Account>[];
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
              child: Text(
                _editPlan
                    ? l10n.txEditPlanTitle
                    : (_isEdit ? l10n.txEditTitle : l10n.txNewTitle),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            // Transfers are always expense; hide the type toggle when rebuilding
            // an installment plan.
            if (!_editPlan) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 1,
                child: SegmentedButton<TxType>(
                  segments: [
                    ButtonSegment(
                        value: TxType.expense,
                        icon: const Icon(Icons.south_west_rounded),
                        label: Text(l10n.txExpense)),
                    ButtonSegment(
                        value: TxType.income,
                        icon: const Icon(Icons.north_east_rounded),
                        label: Text(l10n.txIncome)),
                  ],
                  selected: {_type},
                  onSelectionChanged: (s) => setState(() => _type = s.first),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 2,
              child: MoneyField(
                controller: _amount,
                autofocus: true,
                label: _editPlan ? l10n.txAmountTotal : l10n.txAmount,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 3,
              child: TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                decoration:
                    InputDecoration(labelText: l10n.txDescriptionLabel),
              ),
            ),
            if (accounts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 4,
                child: DropdownButtonFormField<String?>(
                  initialValue: _accountId,
                  decoration: InputDecoration(labelText: l10n.txAccountLabel),
                  items: [
                    DropdownMenuItem(
                        value: null, child: Text(l10n.txNoneSelected)),
                    for (final a in accounts)
                      DropdownMenuItem(
                        value: a.id,
                        child: Row(
                          children: [
                            Icon(a.iconData, size: 20, color: Color(a.colorValue)),
                            const SizedBox(width: AppSpacing.sm),
                            Text(a.name),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (v) => setState(() => _accountId = v),
                ),
              ),
            ],
            if (_type == TxType.expense) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 5,
                child: DropdownButtonFormField<String?>(
                  initialValue: _categoryId,
                  decoration: InputDecoration(labelText: l10n.txCategoryLabel),
                  items: [
                    DropdownMenuItem(
                        value: null, child: Text(l10n.txNoCategory)),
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
              if (!_isEdit || _editPlan) ...[
                const SizedBox(height: AppSpacing.md),
                StaggeredItem(
                  index: 6,
                  child: DropdownButtonFormField<int>(
                    initialValue: _installments,
                    decoration: InputDecoration(
                      labelText: l10n.txInstallmentsLabel,
                      helperText: l10n.txInstallmentsHelper,
                    ),
                    items: [
                      for (var n = 1; n <= 24; n++)
                        DropdownMenuItem(
                          value: n,
                          child: Text(n == 1
                              ? l10n.txInstallmentCash
                              : l10n.txInstallmentCount(n)),
                        ),
                    ],
                    onChanged: (v) => setState(() => _installments = v ?? 1),
                  ),
                ),
                if (_installments > 1) ...[
                  const SizedBox(height: AppSpacing.xs),
                  StaggeredItem(
                    index: 7,
                    child: Builder(builder: (context) {
                      final total = Formatters.parseAmount(_amount.text);
                      if (total == null || total <= 0) return const SizedBox.shrink();
                      return Text(
                        l10n.txInstallmentPreview(_installments,
                            Formatters.money(total / _installments)),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600),
                      );
                    }),
                  ),
                ],
              ],
            ],
            // The plan's start date is kept from the original parcels, so the
            // date picker is hidden when rebuilding the whole plan.
            if (!_editPlan) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 8,
                child: AnimatedPressCard(
                  borderRadius: BorderRadius.circular(14),
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded),
                    label: Text(l10n.txDateLabel(Formatters.date(_date))),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      alignment: Alignment.centerLeft,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 9,
              child: AnimatedPressCard(
                onTap: _saving ? null : _save,
                borderRadius: BorderRadius.circular(16),
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : Text(_editPlan
                          ? l10n.txSavePlan
                          : (_isEdit ? l10n.txSaveChanges : l10n.txSaveNew)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
