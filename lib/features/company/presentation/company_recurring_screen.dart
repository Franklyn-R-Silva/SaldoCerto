// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../transactions/domain/transaction.dart' show TxType;
import '../domain/company_category.dart';
import '../domain/company_recurring_bill.dart';
import 'company_categories_controller.dart';
import 'company_recurring_controller.dart';

/// Manages the active company's recurring bills and generates this month's
/// pending entries from them. Reachable from the company drawer.
class CompanyRecurringScreen extends ConsumerWidget {
  const CompanyRecurringScreen({super.key});

  Future<void> _generate(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    try {
      final count = await ref
          .read(companyRecurringControllerProvider.notifier)
          .generateForMonth();
      if (!context.mounted) return;
      if (count > 0) {
        showSuccessSnackBar(context, l10n.companyRecurringGeneratedOk);
      } else {
        showSuccessSnackBar(context, l10n.companyRecurringNothing);
      }
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
    }
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, CompanyRecurringBill b) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(b.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.companyDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(companyRecurringControllerProvider.notifier).remove(b.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(companyRecurringControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.companyRecurring)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCompanyRecurringSheet(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: MonthSwitcher(),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: () => _generate(context, ref),
                icon: const Icon(Icons.playlist_add_check_rounded),
                label: Text(l10n.companyRecurringGenerate),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Expanded(
            child: AsyncValueView<List<CompanyRecurringBill>>(
              value: async,
              onRetry: () =>
                  ref.invalidate(companyRecurringControllerProvider),
              data: (bills) {
                if (bills.isEmpty) {
                  return Center(child: Text(l10n.companyRecurringEmpty));
                }
                return ListView.separated(
                  itemCount: bills.length,
                  separatorBuilder: (_, _) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final b = bills[i];
                    final color =
                        b.isIncome ? AppColors.income : AppColors.expense;
                    return ListTile(
                      leading: Icon(
                          b.isIncome
                              ? Icons.south_west_rounded
                              : Icons.north_east_rounded,
                          color: color),
                      title: Text(b.name),
                      subtitle:
                          Text('${l10n.companyRecurringDueDay}: ${b.dueDay}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(Formatters.money(b.amount),
                              style: TextStyle(
                                  color: color, fontWeight: FontWeight.w600)),
                          const SizedBox(width: AppSpacing.sm),
                          Switch(
                            value: b.active,
                            onChanged: (v) => ref
                                .read(companyRecurringControllerProvider
                                    .notifier)
                                .toggleActive(b.id, v),
                          ),
                        ],
                      ),
                      onTap: () =>
                          showCompanyRecurringSheet(context, existing: b),
                      onLongPress: () => _confirmDelete(context, ref, b),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom-sheet form to create or edit a recurring bill.
Future<void> showCompanyRecurringSheet(BuildContext context,
    {CompanyRecurringBill? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CompanyRecurringForm(existing: existing),
  );
}

class _CompanyRecurringForm extends ConsumerStatefulWidget {
  const _CompanyRecurringForm({this.existing});

  final CompanyRecurringBill? existing;

  @override
  ConsumerState<_CompanyRecurringForm> createState() =>
      _CompanyRecurringFormState();
}

class _CompanyRecurringFormState extends ConsumerState<_CompanyRecurringForm> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _dueDay = TextEditingController(text: '1');
  TxType _type = TxType.expense;
  String? _categoryId;
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _name.text = e.name;
      _amount.text = e.amount.toStringAsFixed(2).replaceAll('.', ',');
      _dueDay.text = e.dueDay.toString();
      _type = e.type;
      _categoryId = e.categoryId;
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _dueDay.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    final amount = Formatters.parseAmount(_amount.text);
    final day = int.tryParse(_dueDay.text.trim()) ?? 1;
    final dueDay = day < 1 ? 1 : (day > 31 ? 31 : day);
    if (name.isEmpty || amount == null || amount <= 0 || _saving) return;
    setState(() => _saving = true);
    final notifier = ref.read(companyRecurringControllerProvider.notifier);
    try {
      final existing = widget.existing;
      if (existing != null) {
        await notifier.editBill(
          id: existing.id,
          categoryId: _categoryId,
          name: name,
          amount: amount,
          type: _type,
          dueDay: dueDay,
        );
      } else {
        await notifier.addBill(
          categoryId: _categoryId,
          name: name,
          amount: amount,
          type: _type,
          dueDay: dueDay,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets;
    final cats =
        ref.watch(companyCategoriesControllerProvider).asData?.value ??
            const <CompanyCategory>[];
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md,
          viewInsets.bottom + AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_isEdit ? l10n.companyEditEntry : l10n.companyRecurringNew,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<TxType>(
            segments: [
              ButtonSegment(value: TxType.expense, label: Text(l10n.companyOut)),
              ButtonSegment(value: TxType.income, label: Text(l10n.companyIn)),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.sentences,
            decoration:
                InputDecoration(labelText: l10n.companyRecurringNameLabel),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l10n.companyAmount),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _dueDay,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.companyRecurringDueDay),
          ),
          if (cats.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration:
                  InputDecoration(labelText: l10n.companyCategoryLabel),
              items: [
                DropdownMenuItem<String?>(
                    value: null, child: Text(l10n.companyNoCategory)),
                for (final c in cats)
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.companySave),
          ),
        ],
      ),
    );
  }
}
