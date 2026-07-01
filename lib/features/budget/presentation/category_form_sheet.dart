// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/money_field.dart';
import '../domain/category.dart';
import '../domain/category_icons.dart';
import 'categories_controller.dart';

/// Opens the add/edit category sheet. Pass [existing] to edit.
Future<void> showCategoryFormSheet(BuildContext context, {Category? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _CategoryForm(existing: existing),
  );
}

class _CategoryForm extends ConsumerStatefulWidget {
  const _CategoryForm({this.existing});
  final Category? existing;

  @override
  ConsumerState<_CategoryForm> createState() => _CategoryFormState();
}

class _CategoryFormState extends ConsumerState<_CategoryForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _limit;
  late String _iconKey;
  late int _color;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _limit = TextEditingController(
        text: e == null || e.monthlyLimit == 0
            ? ''
            : e.monthlyLimit.toStringAsFixed(2).replaceAll('.', ','));
    _iconKey = e?.iconKey ?? 'category';
    _color = e?.colorValue ?? CategoryIcons.palette.first;
  }

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final limit = Formatters.parseAmount(_limit.text) ?? 0;

    setState(() => _saving = true);
    try {
      final controller = ref.read(categoriesControllerProvider.notifier);
      if (_isEdit) {
        await controller.edit(widget.existing!.copyWith(
          name: _name.text.trim(),
          monthlyLimit: limit,
          iconKey: _iconKey,
          colorValue: _color,
        ));
      } else {
        await controller.add(Category(
          id: '',
          name: _name.text.trim(),
          colorValue: _color,
          iconKey: _iconKey,
          monthlyLimit: limit,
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
            Text(_isEdit ? 'Editar categoria' : 'Nova categoria',
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            MoneyField(
              controller: _limit,
              label: 'Limite mensal',
              validator: (value) {
                final parsed = Formatters.parseAmount(value ?? '');
                if (parsed == null || parsed < 0) return 'Valor inválido';
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.lg),
            _IconPicker(
              selected: _iconKey,
              color: Color(_color),
              onSelected: (k) => setState(() => _iconKey = k),
            ),
            const SizedBox(height: AppSpacing.md),
            _ColorPicker(
              selected: _color,
              onSelected: (c) => setState(() => _color = c),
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

class _IconPicker extends StatelessWidget {
  const _IconPicker({
    required this.selected,
    required this.color,
    required this.onSelected,
  });

  final String selected;
  final Color color;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final entry in CategoryIcons.all.entries)
          InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelected(entry.key),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: selected == entry.key
                    ? color.withValues(alpha: 0.18)
                    : Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: selected == entry.key ? color : Colors.transparent,
                  width: 2,
                ),
              ),
              child: Icon(entry.value,
                  color: selected == entry.key
                      ? color
                      : Theme.of(context).colorScheme.onSurfaceVariant),
            ),
          ),
      ],
    );
  }
}

class _ColorPicker extends StatelessWidget {
  const _ColorPicker({required this.selected, required this.onSelected});

  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final c in CategoryIcons.palette)
          InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: () => onSelected(c),
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Color(c),
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected == c
                      ? Theme.of(context).colorScheme.onSurface
                      : Colors.transparent,
                  width: 3,
                ),
              ),
              child: selected == c
                  ? const Icon(Icons.check, color: Colors.white, size: 20)
                  : null,
            ),
          ),
      ],
    );
  }
}
