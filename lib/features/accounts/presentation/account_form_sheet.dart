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
import '../../budget/domain/category_icons.dart';
import '../domain/account.dart';
import 'accounts_controller.dart';

/// Localized label for an [AccountType].
String _accountTypeLabel(AppLocalizations l10n, AccountType type) =>
    switch (type) {
      AccountType.checking => l10n.accountTypeChecking,
      AccountType.savings => l10n.accountTypeSavings,
      AccountType.cash => l10n.accountTypeCash,
      AccountType.creditCard => l10n.accountTypeCreditCard,
    };

/// Add/edit account sheet. Pass [existing] to edit.
Future<void> showAccountFormSheet(BuildContext context, {Account? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => _AccountForm(existing: existing),
  );
}

class _AccountForm extends ConsumerStatefulWidget {
  const _AccountForm({this.existing});
  final Account? existing;

  @override
  ConsumerState<_AccountForm> createState() => _AccountFormState();
}

/// A single selectable icon chip in the account form.
class _IconOption extends StatelessWidget {
  const _IconOption({
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return AnimatedPressCard(
      pressedScale: 0.88,
      borderRadius: BorderRadius.circular(AppRadii.md),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.base,
        width: 46,
        height: 46,
        decoration: BoxDecoration(
          color: selected
              ? color.withValues(alpha: 0.18)
              : scheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(AppRadii.md),
          border: Border.all(
            color: selected ? color : Colors.transparent,
            width: selected ? 2.5 : 0,
          ),
        ),
        child: Icon(icon,
            size: 22, color: selected ? color : scheme.onSurfaceVariant),
      ),
    );
  }
}

class _AccountFormState extends ConsumerState<_AccountForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _limit;
  late final TextEditingController _opening;
  late AccountType _type;
  late int _color;
  String? _iconKey; // null → use the type's default icon
  int _closingDay = 1;
  // The invoice opening day. Always the day after closing (the billing period is
  // continuous — no calendar gap, so every purchase lands on exactly one
  // invoice). Editable in the form but kept consecutive with [_closingDay]; only
  // [_closingDay] is persisted (opening is derived), so no schema change.
  int _openingDay = 2;
  int _dueDay = 10;
  bool _saving = false;

  /// Wrap-around neighbours so opening/closing stay consecutive across month ends
  /// (day 1's predecessor is 31; day 31's successor is 1). The runtime cycle math
  /// clamps 31 to the real month length.
  int _dayAfter(int d) => d >= 31 ? 1 : d + 1;
  int _dayBefore(int d) => d <= 1 ? 31 : d - 1;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _name = TextEditingController(text: e?.name ?? '');
    _limit = TextEditingController(
        text: e?.creditLimit == null
            ? ''
            : e!.creditLimit!.toStringAsFixed(2).replaceAll('.', ','));
    _opening = TextEditingController(
        text: e == null || e.openingBalance == 0
            ? ''
            : e.openingBalance.toStringAsFixed(2).replaceAll('.', ','));
    _type = e?.type ?? AccountType.checking;
    _color = e?.colorValue ?? CategoryIcons.palette.first;
    // Only adopt a stored key that maps to a known icon; the DB default
    // ('wallet') or anything unknown means "use the type icon".
    _iconKey = (e?.iconKey != null && AccountIcons.all.containsKey(e!.iconKey))
        ? e.iconKey
        : null;
    _closingDay = e?.closingDay ?? 1;
    _openingDay = _dayAfter(_closingDay);
    _dueDay = e?.dueDay ?? 10;
  }

  @override
  void dispose() {
    _name.dispose();
    _limit.dispose();
    _opening.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final isCard = _type == AccountType.creditCard;

    setState(() => _saving = true);
    try {
      final controller = ref.read(accountsControllerProvider.notifier);
      final account = Account(
        id: widget.existing?.id ?? '',
        name: _name.text.trim(),
        type: _type,
        colorValue: _color,
        iconKey: _iconKey,
        creditLimit: isCard ? Formatters.parseAmount(_limit.text) : null,
        openingBalance: isCard ? 0 : (Formatters.parseAmount(_opening.text) ?? 0),
        closingDay: isCard ? _closingDay : null,
        dueDay: isCard ? _dueDay : null,
      );
      if (_isEdit) {
        await controller.edit(account);
      } else {
        await controller.add(account);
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
    final isCard = _type == AccountType.creditCard;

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
                _isEdit ? l10n.accountsEditTitle : l10n.accountsNewTitle,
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
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                    labelText: l10n.accountsNameLabel,
                    hintText: l10n.accountsNameHint),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? l10n.accountsNameRequired
                    : null,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 2,
              child: DropdownButtonFormField<AccountType>(
                initialValue: _type,
                decoration: InputDecoration(labelText: l10n.accountsTypeLabel),
                items: [
                  for (final t in AccountType.values)
                    DropdownMenuItem(
                      value: t,
                      child: Row(
                        children: [
                          Icon(t.icon, size: 20),
                          const SizedBox(width: AppSpacing.sm),
                          Text(_accountTypeLabel(l10n, t)),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _type = v ?? _type),
              ),
            ),
            if (isCard) ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 3,
                child:
                    MoneyField(controller: _limit, label: l10n.accountsCardLimitLabel),
              ),
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 4,
                child: Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        key: ValueKey('opening_$_openingDay'),
                        initialValue: _openingDay,
                        decoration: InputDecoration(
                            labelText: l10n.accountsOpeningDayLabel),
                        items: [
                          for (var d = 1; d <= 31; d++)
                            DropdownMenuItem(
                                value: d, child: Text(l10n.accountsDayOption(d))),
                        ],
                        // Opening and closing are consecutive — the billing
                        // period is continuous, with no un-billed day — so
                        // choosing the opening sets closing to the day before.
                        onChanged: (v) => setState(() {
                          _openingDay = v ?? _openingDay;
                          _closingDay = _dayBefore(_openingDay);
                        }),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        key: ValueKey('closing_$_closingDay'),
                        initialValue: _closingDay,
                        decoration: InputDecoration(
                            labelText: l10n.accountsClosingDayLabel),
                        items: [
                          for (var d = 1; d <= 31; d++)
                            DropdownMenuItem(
                                value: d, child: Text(l10n.accountsDayOption(d))),
                        ],
                        onChanged: (v) => setState(() {
                          _closingDay = v ?? _closingDay;
                          _openingDay = _dayAfter(_closingDay);
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 5,
                child: DropdownButtonFormField<int>(
                  initialValue: _dueDay,
                  decoration:
                      InputDecoration(labelText: l10n.accountsDueDayLabel),
                  items: [
                    for (var d = 1; d <= 31; d++)
                      DropdownMenuItem(
                          value: d, child: Text(l10n.accountsDayOption(d))),
                  ],
                  onChanged: (v) => setState(() => _dueDay = v ?? _dueDay),
                ),
              ),
              const SizedBox(height: 8),
              StaggeredItem(
                index: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.accountsCardCycleSummary(
                          _openingDay, _closingDay, _dueDay),
                      style: Theme.of(context)
                          .textTheme
                          .labelMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(Icons.info_outline_rounded,
                            size: 15,
                            color:
                                Theme.of(context).colorScheme.onSurfaceVariant),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            l10n.accountsCardCycleHelp,
                            style: Theme.of(context)
                                .textTheme
                                .labelSmall
                                ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .onSurfaceVariant,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ] else ...[
              const SizedBox(height: AppSpacing.md),
              StaggeredItem(
                index: 3,
                child: MoneyField(
                  controller: _opening,
                  label: l10n.accountsOpeningBalanceLabel,
                  hint: l10n.accountsOpeningBalanceHint,
                  // Optional: empty means zero; negative allowed (overdraft).
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) return null;
                    return Formatters.parseAmount(v) == null
                        ? l10n.txAmountPositive
                        : null;
                  },
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 5,
              child: Text(
                l10n.accountsColorLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            StaggeredItem(
              index: 6,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final c in CategoryIcons.palette)
                    AnimatedPressCard(
                      pressedScale: 0.88,
                      borderRadius: BorderRadius.circular(AppRadii.xl),
                      onTap: () => setState(() => _color = c),
                      child: AnimatedContainer(
                        duration: AppMotion.base,
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Color(c),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _color == c
                                ? Theme.of(context).colorScheme.onSurface
                                : Colors.transparent,
                            width: _color == c ? 3.5 : 0,
                          ),
                          boxShadow: _color == c
                              ? [
                                  BoxShadow(
                                    color: Color(c).withValues(alpha: 0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ]
                              : [],
                        ),
                        child: _color == c
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 7,
              child: Text(
                l10n.accountsIconLabel,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            StaggeredItem(
              index: 8,
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  // "Padrão do tipo" (no explicit icon → uses the type icon).
                  _IconOption(
                    icon: _type.icon,
                    selected: _iconKey == null,
                    color: Color(_color),
                    onTap: () => setState(() => _iconKey = null),
                  ),
                  for (final entry in AccountIcons.all.entries)
                    _IconOption(
                      icon: entry.value,
                      selected: _iconKey == entry.key,
                      color: Color(_color),
                      onTap: () => setState(() => _iconKey = entry.key),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 9,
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
                      : Text(_isEdit ? l10n.accountsSaveChanges : l10n.accountsCreate),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
