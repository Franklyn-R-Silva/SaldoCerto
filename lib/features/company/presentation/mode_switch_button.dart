// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/purchases/premium_access.dart';
import '../../../core/session/app_context.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../settings/presentation/premium_screen.dart';
import '../data/company_repository.dart';
import '../domain/company.dart';
import 'company_members_screen.dart' show showJoinCompanySheet;
import 'company_providers.dart';

/// App-bar action that switches between the personal app and the company app
/// (and between companies). Present in both shells so the mode is always one tap
/// away — the "two apps in one" entry point.
class ModeSwitchButton extends ConsumerWidget {
  const ModeSwitchButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final ctx = ref.watch(activeContextProvider);
    return IconButton(
      tooltip: l10n.companySwitchTooltip,
      icon: Icon(ctx.isCompany
          ? Icons.business_center_rounded
          : Icons.person_rounded),
      onPressed: () => _openMenu(context, ref),
    );
  }

  Future<void> _openMenu(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final companies = ref.read(myCompaniesProvider).asData?.value ?? const [];
    final active = ref.read(activeContextProvider);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: Text(l10n.companyPersonal),
              trailing: !active.isCompany
                  ? const Icon(Icons.check_rounded, color: AppColors.income)
                  : null,
              onTap: () {
                ref.read(activeContextProvider.notifier).setPersonal();
                Navigator.of(sheetContext).pop();
              },
            ),
            const Divider(height: 1),
            for (final c in companies)
              ListTile(
                leading: const Icon(Icons.business_center_rounded),
                title: Text(c.name),
                trailing: active.companyId == c.id
                    ? const Icon(Icons.check_rounded, color: AppColors.income)
                    : null,
                onTap: () {
                  ref.read(activeContextProvider.notifier).setCompany(c.id);
                  Navigator.of(sheetContext).pop();
                },
              ),
            ListTile(
              leading: const Icon(Icons.add_business_rounded),
              title: Text(l10n.companyNew),
              onTap: () {
                Navigator.of(sheetContext).pop();
                if (ensurePremiumAccess(context,
                    allowed: ref.read(premiumUnlockedProvider))) {
                  showCreateCompanySheet(context, ref);
                }
              },
            ),
            ListTile(
              leading: const Icon(Icons.key_rounded),
              title: Text(l10n.companyJoinByCode),
              onTap: () {
                Navigator.of(sheetContext).pop();
                if (ensurePremiumAccess(context,
                    allowed: ref.read(premiumUnlockedProvider))) {
                  showJoinCompanySheet(context, ref);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Bottom-sheet form to create a company; on success switches into it.
Future<void> showCreateCompanySheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _CreateCompanyForm(),
  );
}

class _CreateCompanyForm extends ConsumerStatefulWidget {
  const _CreateCompanyForm();

  @override
  ConsumerState<_CreateCompanyForm> createState() => _CreateCompanyFormState();
}

class _CreateCompanyFormState extends ConsumerState<_CreateCompanyForm> {
  final _name = TextEditingController();
  final _cnpj = TextEditingController();
  TaxRegime _regime = TaxRegime.none;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _cnpj.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final name = _name.text.trim();
    if (name.isEmpty || _saving) return;
    setState(() => _saving = true);
    try {
      final id = await ref.read(companyRepositoryProvider).createCompany(
            name: name,
            cnpj: _cnpj.text.trim(),
            taxRegime: _regime,
          );
      ref.invalidate(myCompaniesProvider);
      ref.read(activeContextProvider.notifier).setCompany(id);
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
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md,
          viewInsets.bottom + AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.companyNew, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.companyNameLabel),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _cnpj,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l10n.companyCnpjLabel),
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
            onChanged: (v) => setState(() => _regime = v ?? TaxRegime.none),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.companyCreate),
          ),
        ],
      ),
    );
  }
}
