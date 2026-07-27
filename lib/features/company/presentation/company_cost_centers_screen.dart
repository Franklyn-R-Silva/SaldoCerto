// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/session/app_context.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/state_views.dart';
import '../data/company_cost_center_repository.dart';
import '../domain/company_cost_center.dart';
import 'company_members_screen.dart' show companyMyRoleProvider;
import 'company_providers.dart';

/// Departments and projects an entry can be booked against.
///
/// Only owner/admin/financeiro can write here — the `cost centers managed by
/// admins` policy (0040) is the real gate; hiding the buttons just avoids
/// offering an action that would be refused.
class CompanyCostCentersScreen extends ConsumerWidget {
  const CompanyCostCentersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final centresAsync = ref.watch(companyCostCentersProvider);
    final canEdit =
        ref.watch(companyMyRoleProvider).asData?.value?.canManageCostCenters ??
            false;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.companyCostCentersTitle)),
      floatingActionButton: canEdit
          ? FloatingActionButton(
              onPressed: () => showCostCenterFormSheet(context),
              child: const Icon(Icons.add_rounded),
            )
          : null,
      body: AsyncValueView<List<CompanyCostCenter>>(
        value: centresAsync,
        onRetry: () => ref.invalidate(companyCostCentersProvider),
        data: (centres) {
          if (centres.isEmpty) {
            return EmptyView(
              message: l10n.companyCostCenterEmpty,
              icon: Icons.account_tree_outlined,
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: centres.length,
            itemBuilder: (context, i) {
              final centre = centres[i];
              return ListTile(
                leading: Icon(centre.kind == CostCenterKind.project
                    ? Icons.flag_outlined
                    : Icons.apartment_rounded),
                title: Text(centre.label),
                subtitle: Text(_subtitle(l10n, centre)),
                // Inactive centres stay visible so old entries still make
                // sense, but read as muted.
                enabled: centre.active,
                onTap: canEdit
                    ? () => showCostCenterFormSheet(context, existing: centre)
                    : null,
                trailing: canEdit
                    ? IconButton(
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () => _confirmDelete(context, ref, centre),
                      )
                    : null,
              );
            },
          );
        },
      ),
    );
  }

  String _subtitle(AppLocalizations l10n, CompanyCostCenter centre) {
    final parts = <String>[
      centre.kind == CostCenterKind.project
          ? l10n.companyCostCenterKindProject
          : l10n.companyCostCenterKindDepartment,
    ];
    final budget = centre.monthlyBudget;
    if (budget != null) parts.add(Formatters.money(budget));
    if (!centre.active) parts.add(l10n.companyCostCenterInactive);
    return parts.join(' · ');
  }

  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, CompanyCostCenter centre) async {
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.companyCostCenterDeleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ref.read(companyCostCenterRepositoryProvider).delete(centre.id);
      ref.invalidate(companyCostCentersProvider);
    } catch (e) {
      if (context.mounted) {
        showErrorSnackBar(context, localizeError(context, e));
      }
    }
  }
}

Future<void> showCostCenterFormSheet(
  BuildContext context, {
  CompanyCostCenter? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => _CostCenterForm(existing: existing),
  );
}

class _CostCenterForm extends ConsumerStatefulWidget {
  const _CostCenterForm({this.existing});

  final CompanyCostCenter? existing;

  @override
  ConsumerState<_CostCenterForm> createState() => _CostCenterFormState();
}

class _CostCenterFormState extends ConsumerState<_CostCenterForm> {
  late final TextEditingController _name =
      TextEditingController(text: widget.existing?.name ?? '');
  late final TextEditingController _code =
      TextEditingController(text: widget.existing?.code ?? '');
  late final TextEditingController _budget = TextEditingController(
    text: switch (widget.existing?.monthlyBudget) {
      final double v => v.toStringAsFixed(2).replaceAll('.', ','),
      _ => '',
    },
  );
  late CostCenterKind _kind =
      widget.existing?.kind ?? CostCenterKind.department;
  late bool _active = widget.existing?.active ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _code.dispose();
    _budget.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty || _saving) return;
    final companyId = ref.read(activeContextProvider).companyId;
    if (companyId == null) return;
    setState(() => _saving = true);
    final repo = ref.read(companyCostCenterRepositoryProvider);
    try {
      final existing = widget.existing;
      if (existing != null) {
        await repo.update(
          id: existing.id,
          name: name,
          code: _code.text,
          kind: _kind,
          monthlyBudget: Formatters.parseAmount(_budget.text),
          active: _active,
        );
      } else {
        await repo.add(
          companyId: companyId,
          name: name,
          code: _code.text,
          kind: _kind,
          monthlyBudget: Formatters.parseAmount(_budget.text),
        );
      }
      ref.invalidate(companyCostCentersProvider);
      if (!mounted) return;
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            widget.existing == null
                ? l10n.companyCostCenterNew
                : l10n.companyCostCenterEdit,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _name,
            autofocus: true,
            decoration:
                InputDecoration(labelText: l10n.companyCostCenterNameLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _code,
            decoration:
                InputDecoration(labelText: l10n.companyCostCenterCodeLabel),
          ),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<CostCenterKind>(
            segments: [
              ButtonSegment(
                value: CostCenterKind.department,
                label: Text(l10n.companyCostCenterKindDepartment),
              ),
              ButtonSegment(
                value: CostCenterKind.project,
                label: Text(l10n.companyCostCenterKindProject),
              ),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
          const SizedBox(height: AppSpacing.md),
          MoneyField(
            controller: _budget,
            label: l10n.companyCostCenterBudgetLabel,
          ),
          if (widget.existing != null) ...[
            const SizedBox(height: AppSpacing.sm),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l10n.companyCostCenterActiveLabel),
              value: _active,
              onChanged: (v) => setState(() => _active = v),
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
                : Text(l10n.commonSave),
          ),
        ],
      ),
    );
  }
}
