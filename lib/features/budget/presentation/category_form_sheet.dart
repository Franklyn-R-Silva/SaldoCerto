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
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/money_field.dart';
import '../../profile/data/profile_repository.dart';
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
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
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
  late bool _rolloverEnabled;
  CategoryBucket? _bucket;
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
    _rolloverEnabled = e?.rolloverEnabled ?? false;
    _bucket = e?.bucket;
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

    // When the 50/30/20 method is on, ensure a bucket is set (default Needs).
    final uses503020 =
        ref.read(profileProvider).asData?.value.uses503020 ?? false;
    final bucket = uses503020 ? (_bucket ?? CategoryBucket.needs) : _bucket;

    setState(() => _saving = true);
    try {
      final controller = ref.read(categoriesControllerProvider.notifier);
      if (_isEdit) {
        await controller.edit(widget.existing!.copyWith(
          name: _name.text.trim(),
          monthlyLimit: limit,
          iconKey: _iconKey,
          colorValue: _color,
          rolloverEnabled: _rolloverEnabled,
          bucket: bucket,
        ));
      } else {
        await controller.add(Category(
          id: '',
          name: _name.text.trim(),
          monthlyLimit: limit,
          iconKey: _iconKey,
          colorValue: _color,
          rolloverEnabled: _rolloverEnabled,
          bucket: bucket,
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
    final uses503020 =
        ref.watch(profileProvider).asData?.value.uses503020 ?? false;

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
                _isEdit ? l10n.budgetEditCategory : l10n.budgetNewCategoryTitle,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 1,
              child: TextFormField(
                controller: _name,
                autofocus: true,
                textCapitalization: TextCapitalization.sentences,
                decoration:
                    InputDecoration(labelText: l10n.budgetCategoryNameLabel),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.budgetCategoryNameRequired
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 2,
              child: MoneyField(
                controller: _limit,
                label: l10n.budgetMonthlyLimitLabel,
                suffixIcon: Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InfoHint(
                    title: l10n.infoCategoryLimitTitle,
                    message: l10n.infoCategoryLimitBody,
                  ),
                ),
                validator: (value) {
                  // Empty = no limit (uncapped category). _save reads
                  // `parseAmount(...) ?? 0`, so blank must be allowed here.
                  final text = value?.trim() ?? '';
                  if (text.isEmpty) return null;
                  final parsed = Formatters.parseAmount(text);
                  if (parsed == null || parsed < 0) {
                    return l10n.budgetInvalidValue;
                  }
                  return null;
                },
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            StaggeredItem(
              index: 3,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: _rolloverEnabled,
                onChanged: (v) => setState(() => _rolloverEnabled = v),
                title: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(child: Text(l10n.categoryRolloverToggle)),
                    const SizedBox(width: 4),
                    InfoHint(
                      title: l10n.infoRolloverTitle,
                      message: l10n.infoRolloverBody,
                      size: 16,
                    ),
                  ],
                ),
                subtitle: Text(l10n.categoryRolloverToggleSubtitle),
              ),
            ),
            if (uses503020) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 3,
                child: Row(
                  children: [
                    Text(
                      l10n.budgetBucketSectionLabel,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(width: 4),
                    InfoHint(
                      title: l10n.infoBucketPerCategoryTitle,
                      message: l10n.infoBucketPerCategoryBody,
                      size: 16,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              StaggeredItem(
                index: 3,
                child: SegmentedButton<CategoryBucket>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                        value: CategoryBucket.needs,
                        label: Text(l10n.bucketNeeds)),
                    ButtonSegment(
                        value: CategoryBucket.wants,
                        label: Text(l10n.bucketWants)),
                    ButtonSegment(
                        value: CategoryBucket.savings,
                        label: Text(l10n.bucketSavings)),
                  ],
                  selected: {_bucket ?? CategoryBucket.needs},
                  onSelectionChanged: (s) =>
                      setState(() => _bucket = s.first),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 4,
              child: Text(
                l10n.budgetIconLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            StaggeredItem(
              index: 5,
              child: _IconPicker(
                selected: _iconKey,
                color: Color(_color),
                onSelected: (k) => setState(() => _iconKey = k),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 6,
              child: Text(
                l10n.budgetColorLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            StaggeredItem(
              index: 7,
              child: _ColorPicker(
                selected: _color,
                onSelected: (c) => setState(() => _color = c),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 8,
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
                      : Text(_isEdit
                          ? l10n.budgetSaveChanges
                          : l10n.budgetAddCategory),
                ),
              ),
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
          Semantics(
            button: true,
            selected: selected == entry.key,
            label: entry.key,
            child: AnimatedPressCard(
              pressedScale: 0.88,
              borderRadius: BorderRadius.circular(AppRadii.md),
              onTap: () => onSelected(entry.key),
              child: AnimatedContainer(
                duration: AppMotion.base,
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected == entry.key
                      ? color.withValues(alpha: 0.18)
                      : Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: selected == entry.key ? color : Colors.transparent,
                    width: selected == entry.key ? 2.5 : 0,
                  ),
                ),
                child: Icon(entry.value,
                    color: selected == entry.key
                        ? color
                        : Theme.of(context).colorScheme.onSurfaceVariant),
              ),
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
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: AppSpacing.sm,
      runSpacing: AppSpacing.sm,
      children: [
        for (final (i, c) in CategoryIcons.palette.indexed)
          Semantics(
            button: true,
            selected: selected == c,
            label: l10n.a11yColorOption(i + 1),
            child: AnimatedPressCard(
              pressedScale: 0.88,
              borderRadius: BorderRadius.circular(AppRadii.xl),
              onTap: () => onSelected(c),
              // Keep a 48dp tap target even though the swatch is 42dp, so it
              // meets the Material minimum without enlarging the visual dot.
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: AnimatedContainer(
                    duration: AppMotion.base,
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: Color(c),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: selected == c
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                        width: selected == c ? 3.5 : 0,
                      ),
                      boxShadow: selected == c
                          ? [
                              BoxShadow(
                                color: Color(c).withValues(alpha: 0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              )
                            ]
                          : [],
                    ),
                    child: selected == c
                        ? const Icon(Icons.check_rounded,
                            color: Colors.white, size: 20)
                        : null,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
