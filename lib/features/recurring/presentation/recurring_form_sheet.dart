// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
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
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final amount = Formatters.parseAmount(_amount.text)!;

    setState(() => _saving = true);
    try {
      final controller = ref.read(recurringControllerProvider.notifier);
      if (_isEdit) {
        await controller.edit(widget.existing!.copyWith(
          name: _name.text.trim(),
          amount: amount,
          dueDay: _dueDay,
          categoryId: _categoryId,
        ));
      } else {
        await controller.add(RecurringBill(
          id: '',
          categoryId: _categoryId,
          name: _name.text.trim(),
          amount: amount,
          dueDay: _dueDay,
          active: true,
        ));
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
            Text(_isEdit ? 'Editar conta' : 'Nova conta fixa',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                  labelText: 'Nome', hintText: 'Aluguel, Netflix...'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            MoneyField(controller: _amount),
            const SizedBox(height: AppSpacing.md),
            DropdownButtonFormField<int>(
              initialValue: _dueDay,
              decoration: const InputDecoration(labelText: 'Dia do vencimento'),
              items: [
                for (var d = 1; d <= 31; d++)
                  DropdownMenuItem(value: d, child: Text('Dia $d')),
              ],
              onChanged: (v) => setState(() => _dueDay = v ?? _dueDay),
            ),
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
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : Text(_isEdit ? 'Salvar' : 'Adicionar'),
            ),
          ],
        ),
      ),
    );
  }
}
