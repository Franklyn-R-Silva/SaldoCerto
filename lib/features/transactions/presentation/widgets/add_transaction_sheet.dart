// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/widgets/animations/animated_press_card.dart';
import 'package:saldocerto/core/widgets/animations/staggered_item.dart';
import 'package:saldocerto/core/widgets/money_field.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/accounts/application/accounts_providers.dart';
import 'package:saldocerto/features/accounts/domain/models/account.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/application/tx_templates_provider.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/competence.dart';
import 'package:saldocerto/features/transactions/domain/installment_math.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/features/transactions/domain/models/tx_template.dart';
import 'package:saldocerto/features/transactions/presentation/widgets/category_picker_field.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Opens the transaction sheet. Pass [existing] to edit instead of add, or
/// [template] to pre-fill a new entry from a saved favorite.
///
/// When editing one parcel of an installment purchase, first asks whether to
/// edit just that parcel or the whole plan (which re-splits the total).
Future<void> showAddTransactionSheet(BuildContext context, {Tx? existing, TxTemplate? template}) async {
  var editWholePlan = false;
  if (existing != null && existing.isInstallment) {
    final l10n = AppLocalizations.of(context);
    final choice = await showDialog<_EditScope>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        title: Text(l10n.txInstallmentEditTitle),
        content: Text(l10n.txInstallmentEditBody(existing.installmentTotal ?? 0)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l10n.commonCancel)),
          TextButton(onPressed: () => Navigator.pop(ctx, _EditScope.one), child: Text(l10n.txEditScopeOne)),
          FilledButton(onPressed: () => Navigator.pop(ctx, _EditScope.all), child: Text(l10n.txEditScopeAll)),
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
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet))),
    builder: (_) => _AddTransactionForm(existing: existing, editWholePlan: editWholePlan, template: template),
  );
}

enum _EditScope { one, all }

class _AddTransactionForm extends ConsumerStatefulWidget {
  const _AddTransactionForm({this.existing, this.editWholePlan = false, this.template});
  final Tx? existing;
  final TxTemplate? template;

  /// When true, editing rebuilds the whole installment plan (re-splits the
  /// total across the parcels) instead of touching a single row.
  final bool editWholePlan;

  @override
  ConsumerState<_AddTransactionForm> createState() => _AddTransactionFormState();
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
  List<String> _tags = const [];
  bool _saving = false;
  bool _saveAsFavorite = false;

  /// Installment input mode: false = the amount field is the TOTAL (split evenly
  /// across parcels — interest-free); true = it's the per-parcel value (total =
  /// parcel × count — the "parcelado com juros" (installments with interest) the
  /// checkout quotes).
  bool _perParcel = false;

  /// Optional cash ("à vista") price, used only to reveal the interest of a
  /// financed purchase; never persisted.
  late final TextEditingController _cashPrice;

  // Ids currently available in the pickers, refreshed each build. A category or
  // account deleted after this row was created leaves a dangling id; these guard
  // the dropdowns (which assert on an unknown value) and the save payload.
  Set<String> _validCategoryIds = const {};
  Set<String> _validAccountIds = const {};

  bool get _isEdit => widget.existing != null;
  bool get _editPlan => widget.editWholePlan;

  /// The pre-filled amount text, so an async exact-total load can tell whether
  /// the user has since edited the field (and must not be overwritten).
  String _initialAmountText = '';

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    // In whole-plan edit mode the amount field holds the TOTAL so the user
    // re-splits the purchase value; otherwise it's the row's amount. Parcels can
    // differ by a cent, so `parcel × count` is only an estimate — it's refined
    // to the exact group sum by [_loadExactPlanTotal].
    _initialAmountText = e == null
        ? ''
        : (_editPlan ? e.amount * (e.installmentTotal ?? 1) : e.amount).toStringAsFixed(2).replaceAll('.', ',');
    // A favorite pre-fills a brand-new entry (never used when editing).
    final tpl = e == null ? widget.template : null;
    if (tpl != null) {
      _initialAmountText = tpl.amount <= 0 ? '' : tpl.amount.toStringAsFixed(2).replaceAll('.', ',');
    }
    _amount = TextEditingController(text: _initialAmountText);
    _cashPrice = TextEditingController();
    // Keep the live installment preview (per-parcel value, total, interest) in
    // sync as the amount / cash-price are typed.
    _amount.addListener(_refreshPreview);
    _cashPrice.addListener(_refreshPreview);
    _description = TextEditingController(text: e?.description ?? tpl?.description ?? '');
    _type = e?.type ?? tpl?.type ?? TxType.expense;
    _categoryId = e?.categoryId ?? tpl?.categoryId;
    _accountId = e?.accountId ?? tpl?.accountId;
    _date = e?.occurredOn ?? DateTime.now();
    _tags = e?.tags.toList() ?? tpl?.tags.toList() ?? const [];
    if (_editPlan) {
      _installments = e?.installmentTotal ?? 1;
      final group = e?.installmentGroup;
      if (group != null) unawaited(_loadExactPlanTotal(group));
    }
  }

  /// Replaces the estimated total with the exact sum of the group's parcels
  /// (fetched across months), unless the user already edited the field.
  Future<void> _loadExactPlanTotal(String groupId) async {
    final parcels = await ref.read(transactionRepositoryProvider).fetchInstallmentGroup(groupId);
    if (!mounted || parcels.isEmpty) return;
    // Don't clobber a value the user has started typing.
    if (_amount.text != _initialAmountText) return;
    final total = parcels.fold<double>(0, (sum, t) => sum + t.amount);
    _amount.text = total.toStringAsFixed(2).replaceAll('.', ',');
  }

  void _addTag(String raw) {
    final tag = raw.trim();
    if (tag.isEmpty || _tags.contains(tag)) return;
    setState(() => _tags = [..._tags, tag]);
  }

  void _removeTag(String tag) => setState(() => _tags = _tags.where((t) => t != tag).toList());

  void _refreshPreview() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _amount.dispose();
    _cashPrice.dispose();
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
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context);
    final amount = Formatters.parseAmount(_amount.text);
    if (amount == null || amount <= 0) {
      showErrorSnackBar(context, l10n.txAmountPositive);
      return;
    }
    // Drop a category/account id that no longer exists (deleted since this row
    // was created) so we never persist a dangling foreign key.
    final categoryId = _validCategoryIds.contains(_categoryId) ? _categoryId : null;
    final accountId = _validAccountIds.contains(_accountId) ? _accountId : null;

    // Friction at the moment of spending: for a plain new expense, warn if this
    // amount pushes its category past 80%/100% of budget — the "app that says
    // no". Installments/edits keep the old flow to avoid double-prompts.
    if (!_isEdit &&
        !_editPlan &&
        _type == TxType.expense &&
        _installments == 1 &&
        categoryId != null &&
        _countsInSelectedMonth(accountId)) {
      final proceed = await _confirmBudgetCrossing(categoryId, amount);
      if (!proceed) return;
      if (!mounted) return;
    }

    setState(() => _saving = true);
    try {
      final controller = ref.read(transactionsControllerProvider.notifier);
      if (_editPlan) {
        await controller.replaceInstallmentGroup(
          oldGroupId: widget.existing!.installmentGroup!,
          categoryId: categoryId,
          // Same rule as a new plan: in per-parcel mode the field is one parcel.
          totalAmount: _perParcel ? amount * _installments : amount,
          description: _description.text.trim(),
          count: _installments,
          accountId: accountId,
          tags: _tags,
        );
      } else if (_isEdit) {
        await controller.edit(
          id: widget.existing!.id,
          categoryId: _type == TxType.expense ? categoryId : null,
          amount: amount,
          description: _description.text.trim(),
          occurredOn: _date,
          type: _type,
          accountId: accountId,
          tags: _tags,
        );
      } else if (_type == TxType.expense && _installments > 1) {
        // In per-parcel mode the field holds one parcel, so the plan total is
        // parcel × count; otherwise the field already is the total.
        final totalAmount = _perParcel ? amount * _installments : amount;
        await controller.addInstallments(
          categoryId: categoryId,
          totalAmount: totalAmount,
          description: _description.text.trim(),
          firstDate: _date,
          count: _installments,
          accountId: accountId,
          tags: _tags,
        );
      } else {
        await controller.add(
          categoryId: _type == TxType.expense ? categoryId : null,
          amount: amount,
          description: _description.text.trim(),
          occurredOn: _date,
          type: _type,
          accountId: accountId,
          tags: _tags,
        );
      }
      // Persist a quick-entry favorite from the values just saved (new entries).
      if (!_isEdit && !_editPlan && _saveAsFavorite) {
        final desc = _description.text.trim();
        final label = desc.isNotEmpty
            ? desc
            : (ref.read(categoryLookupProvider)[categoryId]?.name ?? l10n.quickAddFavorite);
        await ref
            .read(txTemplatesProvider.notifier)
            .add(
              TxTemplate(
                id: const Uuid().v4(),
                label: label,
                type: _type,
                amount: amount,
                description: desc,
                categoryId: _type == TxType.expense ? categoryId : null,
                accountId: accountId,
                tags: _tags,
              ),
            );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// Whether the expense being saved counts in the month on screen — the one
  /// [categorySpendProvider] (and so the budget alert) is computed for. A card
  /// purchase after the closing day counts on the next invoice's month.
  bool _countsInSelectedMonth(String? accountId) {
    final account = ref.read(accountLookupProvider)[accountId];
    final competence = competenceFor(_date, account != null && account.isCard ? account.closingDay : null);
    final selected = ref.read(selectedMonthProvider);
    return competence.year == selected.year && competence.month == selected.month;
  }

  /// Shows the budget-crossing confirmation for [categoryId]+[amount], if this
  /// expense trips the 80%/100% threshold. Returns true when there's nothing to
  /// warn about or the user confirms; false when they back out.
  Future<bool> _confirmBudgetCrossing(String categoryId, double amount) async {
    final l10n = AppLocalizations.of(context);
    final spends = ref.read(categorySpendProvider);
    CategorySpend? cs;
    for (final s in spends) {
      if (s.category.id == categoryId) {
        cs = s;
        break;
      }
    }
    if (cs == null) return true;
    final alert = budgetAlertForExpense(spend: cs, amount: amount);
    if (alert == null) return true;

    final overBudget = alert.level == BudgetAlertLevel.overBudget;
    final body = overBudget
        ? l10n.txBudgetAlertOverBody(Formatters.money(alert.overBy), alert.categoryName)
        : l10n.txBudgetAlertNearBody(alert.percentUsed, alert.categoryName, Formatters.money(alert.remainingAfter));

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        icon: Icon(
          overBudget ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
          color: overBudget ? AppColors.expense : AppColors.warning,
        ),
        title: Text(l10n.txBudgetAlertTitle),
        content: Text(body),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.commonCancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l10n.txBudgetAlertConfirm)),
        ],
      ),
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final categories = ref.watch(categoriesControllerProvider).asData?.value ?? const <Category>[];
    final accounts = ref.watch(accountsControllerProvider).asData?.value ?? const <Account>[];
    final tagSuggestions = ref.watch(monthTagsProvider);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    _validCategoryIds = {for (final c in categories) c.id};
    _validAccountIds = {for (final a in accounts) a.id};
    final safeAccountId = _validAccountIds.contains(_accountId) ? _accountId : null;
    final safeCategoryId = _validCategoryIds.contains(_categoryId) ? _categoryId : null;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + bottomInset),
      child: Form(
        key: _formKey,
        // Surface field errors (amount must be positive, cash price) as the user
        // types/leaves a field, not only when they hit save — so the fix is
        // visible where the mistake is, not after a failed submit.
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StaggeredItem(
              index: 0,
              child: Text(
                _editPlan ? l10n.txEditPlanTitle : (_isEdit ? l10n.txEditTitle : l10n.txNewTitle),
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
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
                      label: Text(l10n.txExpense),
                    ),
                    ButtonSegment(
                      value: TxType.income,
                      icon: const Icon(Icons.north_east_rounded),
                      label: Text(l10n.txIncome),
                    ),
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
                label: _installments > 1 && _perParcel
                    ? l10n.txAmountParcel
                    : (_editPlan ? l10n.txAmountTotal : l10n.txAmount),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 3,
              child: TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(labelText: l10n.txDescriptionLabel),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 4,
              child: _TagInput(tags: _tags, suggestions: tagSuggestions, onAdd: _addTag, onRemove: _removeTag),
            ),
            if (accounts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 5,
                child: DropdownButtonFormField<String?>(
                  initialValue: safeAccountId,
                  decoration: InputDecoration(labelText: l10n.txAccountLabel),
                  items: [
                    DropdownMenuItem(value: null, child: Text(l10n.txNoneSelected)),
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
            // Credit-card expense → surface which invoice it lands on. The
            // purchase counts on the month the card's invoice closes (its
            // competence), so a buy after closing shows the next invoice.
            if (_type == TxType.expense)
              Builder(
                builder: (context) {
                  Account? card;
                  for (final a in accounts) {
                    if (a.id == _accountId && a.isCard) card = a;
                  }
                  if (card == null) return const SizedBox.shrink();
                  final invoiceMonth = competenceFor(_date, card.closingDay);
                  final due = cardCycleFor(card, invoiceMonth).dueDate;
                  final theme = Theme.of(context);
                  return Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.sm),
                    child: Row(
                      children: [
                        Icon(Icons.receipt_long_rounded, size: 16, color: theme.colorScheme.primary),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.txCardInvoiceInfo(Formatters.monthYear(invoiceMonth), Formatters.date(due)),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            if (_type == TxType.expense) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 6,
                child: CategoryPickerField(
                  categories: categories,
                  selectedId: safeCategoryId,
                  onChanged: (v) => setState(() => _categoryId = v),
                ),
              ),
              if (!_isEdit || _editPlan) ...[
                const SizedBox(height: AppSpacing.md),
                StaggeredItem(
                  index: 7,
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
                          child: Text(n == 1 ? l10n.txInstallmentCash : l10n.txInstallmentCount(n)),
                        ),
                    ],
                    onChanged: (v) => setState(() => _installments = v ?? 1),
                  ),
                ),
                if (_installments > 1) ...[
                  const SizedBox(height: AppSpacing.sm),
                  // "Parcelado com juros" is quoted as "12x de R$X", so let the
                  // user enter the parcel value directly instead of the total.
                  StaggeredItem(
                    index: 8,
                    child: SegmentedButton<bool>(
                      showSelectedIcon: false,
                      segments: [
                        ButtonSegment(value: false, label: Text(l10n.txInstallmentByTotal)),
                        ButtonSegment(value: true, label: Text(l10n.txInstallmentByParcel)),
                      ],
                      selected: {_perParcel},
                      onSelectionChanged: (s) => setState(() => _perParcel = s.first),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  // Optional cash price → reveals the financing interest.
                  StaggeredItem(
                    index: 9,
                    child: MoneyField(
                      controller: _cashPrice,
                      label: l10n.txInstallmentCashPrice,
                      validator: (value) {
                        final s = (value ?? '').trim();
                        if (s.isEmpty) return null; // optional field
                        final parsed = Formatters.parseAmount(s);
                        return (parsed == null || parsed <= 0) ? l10n.txAmountPositive : null;
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  StaggeredItem(
                    index: 10,
                    child: Builder(
                      builder: (context) {
                        final entered = Formatters.parseAmount(_amount.text);
                        if (entered == null || entered <= 0) {
                          return const SizedBox.shrink();
                        }
                        final parcel = _perParcel ? entered : entered / _installments;
                        final total = _perParcel ? entered * _installments : entered;
                        // Last parcel = start month advanced by (count - 1) months.
                        final endMonth = DateTime(_date.year, _date.month + (_installments - 1), 1);
                        final theme = Theme.of(context);
                        final cash = Formatters.parseAmount(_cashPrice.text);
                        final children = <Widget>[
                          Text(
                            l10n.txInstallmentPreviewTotal(
                              _installments,
                              Formatters.money(parcel),
                              Formatters.money(total),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.txInstallmentEndsOn(Formatters.monthYear(endMonth)),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ];
                        if (cash != null && cash > 0 && total > cash) {
                          final interest = installmentInterest(cashPrice: cash, parcel: parcel, count: _installments);
                          final rate = installmentMonthlyRate(cashPrice: cash, parcel: parcel, count: _installments);
                          children
                            ..add(const SizedBox(height: 2))
                            ..add(
                              Text(
                                rate == null || rate <= 0
                                    ? l10n.txInstallmentInterest(Formatters.money(interest))
                                    : l10n.txInstallmentInterestRate(
                                        Formatters.money(interest),
                                        (rate * 100).toStringAsFixed(1).replaceAll('.', ','),
                                      ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.expense,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            );
                        }
                        return Column(crossAxisAlignment: CrossAxisAlignment.start, children: children);
                      },
                    ),
                  ),
                ],
              ],
            ],
            // The plan's start date is kept from the original parcels, so the
            // date picker is hidden when rebuilding the whole plan.
            if (!_editPlan) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 9,
                child: AnimatedPressCard(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  child: OutlinedButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_today_rounded),
                    label: Text(l10n.txDateLabel(Formatters.date(_date))),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(52),
                      alignment: Alignment.centerLeft,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.md)),
                    ),
                  ),
                ),
              ),
            ],
            if (!_isEdit && !_editPlan) ...[
              const SizedBox(height: AppSpacing.sm),
              StaggeredItem(
                index: 10,
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _saveAsFavorite,
                  onChanged: (v) => setState(() => _saveAsFavorite = v),
                  secondary: const Icon(Icons.star_outline_rounded),
                  title: Text(l10n.quickAddSaveFavorite),
                  subtitle: Text(l10n.quickAddSaveFavoriteDesc),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 11,
              child: AnimatedPressCard(
                onTap: _saving ? null : _save,
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                        )
                      : Text(_editPlan ? l10n.txSavePlan : (_isEdit ? l10n.txSaveChanges : l10n.txSaveNew)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Free-text tag entry: a field that adds the typed tag on submit, a [Wrap] of
/// deletable chips for the current tags, and one-tap chips to reuse tags
/// already seen this month ([suggestions]).
class _TagInput extends StatefulWidget {
  const _TagInput({required this.tags, required this.suggestions, required this.onAdd, required this.onRemove});

  final List<String> tags;
  final List<String> suggestions;
  final ValueChanged<String> onAdd;
  final ValueChanged<String> onRemove;

  @override
  State<_TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<_TagInput> {
  final _controller = TextEditingController();

  void _submit(String raw) {
    if (raw.trim().isEmpty) return;
    widget.onAdd(raw);
    _controller.clear();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    // Suggestions not already applied to this transaction.
    final unused = widget.suggestions.where((s) => !widget.tags.contains(s)).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _controller,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: l10n.txTagsLabel,
            hintText: l10n.txTagsHint,
            prefixIcon: const Icon(Icons.label_outline_rounded, size: 20),
            suffixIcon: IconButton(
              icon: const Icon(Icons.add_rounded),
              tooltip: l10n.txTagsAdd,
              onPressed: () => _submit(_controller.text),
            ),
          ),
          onSubmitted: _submit,
        ),
        if (widget.tags.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final tag in widget.tags)
                InputChip(
                  label: Text(tag),
                  onDeleted: () => widget.onRemove(tag),
                  deleteIcon: const Icon(Icons.close_rounded, size: 16),
                ),
            ],
          ),
        ],
        if (unused.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.xs,
            children: [
              for (final s in unused)
                ActionChip(
                  avatar: const Icon(Icons.add_rounded, size: 16),
                  label: Text(s),
                  onPressed: () => widget.onAdd(s),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
