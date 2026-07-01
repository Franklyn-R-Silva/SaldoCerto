// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/money_field.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../domain/transaction.dart';
import 'transactions_controller.dart';

/// Opens the transaction sheet. Pass [existing] to edit instead of add.
Future<void> showAddTransactionSheet(BuildContext context, {Tx? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _AddTransactionForm(existing: existing),
  );
}

class _AddTransactionForm extends ConsumerStatefulWidget {
  const _AddTransactionForm({this.existing});
  final Tx? existing;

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

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _amount = TextEditingController(
        text: e == null
            ? ''
            : e.amount.toStringAsFixed(2).replaceAll('.', ','));
    _description = TextEditingController(text: e?.description ?? '');
    _type = e?.type ?? TxType.expense;
    _categoryId = e?.categoryId;
    _accountId = e?.accountId;
    _date = e?.occurredOn ?? DateTime.now();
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
      lastDate: DateTime(DateTime.now().year + 1, 12, 31),
      locale: const Locale('pt', 'BR'),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = Formatters.parseAmount(_amount.text)!;

    setState(() => _saving = true);
    try {
      final controller = ref.read(transactionsControllerProvider.notifier);
      if (_isEdit) {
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
      if (mounted) showErrorSnackBar(context, mapError(e).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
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
            Text(_isEdit ? 'Editar lançamento' : 'Novo lançamento',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.md),
            SegmentedButton<TxType>(
              segments: const [
                ButtonSegment(
                    value: TxType.expense,
                    icon: Icon(Icons.south_west),
                    label: Text('Despesa')),
                ButtonSegment(
                    value: TxType.income,
                    icon: Icon(Icons.north_east),
                    label: Text('Receita')),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() => _type = s.first),
            ),
            const SizedBox(height: AppSpacing.md),
            MoneyField(controller: _amount, autofocus: true),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _description,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Descrição'),
            ),
            if (accounts.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String?>(
                initialValue: _accountId,
                decoration: const InputDecoration(labelText: 'Conta / Cartão'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Nenhuma')),
                  for (final a in accounts)
                    DropdownMenuItem(
                      value: a.id,
                      child: Row(
                        children: [
                          Icon(a.type.icon, size: 20, color: Color(a.colorValue)),
                          const SizedBox(width: AppSpacing.sm),
                          Text(a.name),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _accountId = v),
              ),
            ],
            if (_type == TxType.expense) ...[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String?>(
                initialValue: _categoryId,
                decoration: const InputDecoration(labelText: 'Categoria'),
                items: [
                  const DropdownMenuItem(value: null, child: Text('Sem categoria')),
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
              if (!_isEdit) ...[
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<int>(
                initialValue: _installments,
                decoration: const InputDecoration(
                  labelText: 'Parcelas',
                  helperText: 'Compra dividida em vezes',
                ),
                items: [
                  for (var n = 1; n <= 24; n++)
                    DropdownMenuItem(
                      value: n,
                      child: Text(n == 1 ? 'À vista' : '${n}x'),
                    ),
                ],
                onChanged: (v) => setState(() => _installments = v ?? 1),
              ),
              if (_installments > 1) ...[
                const SizedBox(height: AppSpacing.xs),
                Builder(builder: (context) {
                  final total = Formatters.parseAmount(_amount.text);
                  if (total == null || total <= 0) return const SizedBox.shrink();
                  return Text(
                    '$_installments x de ${Formatters.money(total / _installments)} '
                    '(uma por mês)',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant),
                  );
                }),
              ],
              ],
            ],
            const SizedBox(height: AppSpacing.md),
            OutlinedButton.icon(
              onPressed: _pickDate,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Data: ${Formatters.date(_date)}'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
                alignment: Alignment.centerLeft,
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }
}
