// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/session/app_context.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../data/company_repository.dart';
import '../domain/company.dart';
import '../domain/company_member.dart';
import 'company_avatar.dart';
import 'company_logo_picker_sheet.dart';
import 'company_providers.dart';

/// Edits the active company's cadastro: name, CNPJ and tax regime. Only the
/// owner or an admin can save — the fields are read-only for other members. The
/// CNAE field arrives in Fase 2 (migration 0035) and is intentionally absent
/// here so this screen needs no schema change.
class CompanySettingsScreen extends ConsumerStatefulWidget {
  const CompanySettingsScreen({super.key});

  @override
  ConsumerState<CompanySettingsScreen> createState() =>
      _CompanySettingsScreenState();
}

class _CompanySettingsScreenState extends ConsumerState<CompanySettingsScreen> {
  final _name = TextEditingController();
  final _cnpj = TextEditingController();
  final _cnae = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  TaxRegime _regime = TaxRegime.none;
  CompanyAccessMode _accessMode = CompanyAccessMode.flat;
  bool _requireCostCenter = false;
  bool _saving = false;
  CompanyRole? _role;

  @override
  void initState() {
    super.initState();
    final company = ref.read(activeCompanyProvider);
    if (company != null) {
      _name.text = company.name;
      _cnpj.text = company.cnpj ?? '';
      _cnae.text = company.cnae ?? '';
      _email.text = company.email ?? '';
      _phone.text = company.phone ?? '';
      _regime = company.taxRegime;
      _accessMode = company.accessMode;
      _requireCostCenter = company.requireCostCenter;
    }
    _loadRole();
  }

  Future<void> _loadRole() async {
    final company = ref.read(activeCompanyProvider);
    if (company == null) return;
    try {
      final role = await ref.read(companyRepositoryProvider).myRole(company.id);
      if (mounted) setState(() => _role = role);
    } catch (_) {
      // A failed role read just leaves the form read-only; not fatal.
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _cnpj.dispose();
    _cnae.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final company = ref.read(activeCompanyProvider);
    final name = _name.text.trim();
    if (company == null || name.isEmpty || _saving) return;
    setState(() => _saving = true);
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(companyRepositoryProvider).updateCompany(
            id: company.id,
            name: name,
            cnpj: _cnpj.text.trim(),
            cnae: _cnae.text.trim(),
            taxRegime: _regime,
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            accessMode: _accessMode,
            requireCostCenter: _requireCostCenter,
          );
      ref.invalidate(myCompaniesProvider);
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.companySettingsSaved);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  /// Owner-only: archives the active company after a type-the-name confirmation,
  /// then switches back to personal mode. Soft delete — the rows stay in the DB
  /// but the company vanishes from every member's list via RLS.
  Future<void> _archive() async {
    final company = ref.read(activeCompanyProvider);
    if (company == null) return;
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        // Built once per showDialog; only the inner StatefulBuilder rebuilds on
        // keystrokes, so the controller (and its text) survives.
        final controller = TextEditingController();
        return StatefulBuilder(
          builder: (context, setLocal) {
            final matches = controller.text.trim() == company.name;
            return AlertDialog(
              icon: const Icon(Icons.warning_amber_rounded,
                  color: AppColors.expense),
              title: Text(l10n.companyArchiveConfirmTitle),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.companyArchiveConfirmBody),
                  const SizedBox(height: AppSpacing.md),
                  TextField(
                    controller: controller,
                    autofocus: true,
                    decoration: InputDecoration(
                        labelText: l10n.companyArchiveTypeName(company.name)),
                    onChanged: (_) => setLocal(() {}),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                      backgroundColor: AppColors.expense),
                  onPressed: matches
                      ? () => Navigator.of(dialogContext).pop(true)
                      : null,
                  child: Text(l10n.companyArchive),
                ),
              ],
            );
          },
        );
      },
    );
    if (confirmed != true || !mounted) return;
    try {
      await ref.read(companyRepositoryProvider).archiveCompany(company.id);
      ref.read(activeContextProvider.notifier).setPersonal();
      ref.invalidate(myCompaniesProvider);
      if (!mounted) return;
      showSuccessSnackBar(context, l10n.companyArchived);
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canEdit = _role?.canManageMembers ?? false;
    // Watched (not read): the logo picker writes through the repository, so the
    // preview here has to rebuild when the company list is invalidated.
    final company = ref.watch(activeCompanyProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.companySettings)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (company != null) ...[
            Center(
              child: Column(
                children: [
                  CompanyAvatar.of(company, radius: 44),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton.icon(
                    onPressed: canEdit
                        ? () => showCompanyLogoPickerSheet(context)
                        : null,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: Text(l10n.companyLogoChange),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
          ],
          if (!canEdit)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Text(
                l10n.companyOnlyOwnerEdit,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.warning),
              ),
            ),
          TextField(
            controller: _name,
            enabled: canEdit,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.companyNameLabel),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _cnpj,
            enabled: canEdit,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.companyCnpjLabel),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _cnae,
            enabled: canEdit,
            decoration: InputDecoration(labelText: l10n.companyCnaeLabel),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _email,
            enabled: canEdit,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(labelText: l10n.companyEmailLabel),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _phone,
            enabled: canEdit,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(labelText: l10n.companyPhoneLabel),
          ),
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<TaxRegime>(
            initialValue: _regime,
            decoration: InputDecoration(labelText: l10n.companyTaxRegimeLabel),
            items: [
              DropdownMenuItem(
                  value: TaxRegime.none, child: Text(l10n.companyRegimeNone)),
              DropdownMenuItem(
                  value: TaxRegime.mei, child: Text(l10n.companyRegimeMei)),
              DropdownMenuItem(
                  value: TaxRegime.simples,
                  child: Text(l10n.companyRegimeSimples)),
            ],
            onChanged: canEdit
                ? (v) => setState(() => _regime = v ?? TaxRegime.none)
                : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.companyAccessModeTitle,
            style: Theme.of(context).textTheme.labelLarge,
          ),
          const SizedBox(height: AppSpacing.sm),
          // Opt-in, never automatic: switching to hierarchy narrows what every
          // colaborador can see, so it has to be a deliberate choice.
          // RadioGroup.onChanged is non-nullable, so read-only is expressed by
          // swallowing the change and blocking the taps, not by a null handler.
          IgnorePointer(
            ignoring: !canEdit,
            child: RadioGroup<CompanyAccessMode>(
              groupValue: _accessMode,
              onChanged: (v) {
                if (!canEdit) return;
                setState(() => _accessMode = v ?? _accessMode);
              },
              child: Column(
                children: [
                  RadioListTile<CompanyAccessMode>(
                    contentPadding: EdgeInsets.zero,
                    value: CompanyAccessMode.flat,
                    title: Text(l10n.companyAccessModeFlat),
                    subtitle: Text(l10n.companyAccessModeFlatDesc),
                  ),
                  RadioListTile<CompanyAccessMode>(
                    contentPadding: EdgeInsets.zero,
                    value: CompanyAccessMode.hierarchy,
                    title: Text(l10n.companyAccessModeHierarchy),
                    subtitle: Text(l10n.companyAccessModeHierarchyDesc),
                  ),
                ],
              ),
            ),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.companyRequireCostCenterLabel),
            subtitle: Text(l10n.companyRequireCostCenterDesc),
            value: _requireCostCenter,
            onChanged: canEdit
                ? (v) => setState(() => _requireCostCenter = v)
                : null,
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: (!canEdit || _saving) ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.companySave),
          ),
          // Owner-only danger zone: archive (soft delete) the company.
          if (_role == CompanyRole.owner) ...[
            const SizedBox(height: AppSpacing.xl),
            const Divider(),
            Text(
              l10n.companyDangerZone,
              style: Theme.of(context)
                  .textTheme
                  .labelLarge
                  ?.copyWith(color: AppColors.expense),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.expense),
              onPressed: _archive,
              icon: const Icon(Icons.archive_rounded),
              label: Text(l10n.companyArchive),
            ),
          ],
        ],
      ),
    );
  }
}
