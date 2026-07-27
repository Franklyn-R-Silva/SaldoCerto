// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/session/app_context.dart';
import '../domain/company.dart';
import 'company_assistant_screen.dart';
import 'company_categories_screen.dart';
import 'company_members_screen.dart';
import 'company_providers.dart';
import 'company_recurring_screen.dart';
import 'company_reports_screen.dart';
import 'company_settings_screen.dart';

/// The company-mode navigation drawer — the single home for everything that
/// does not fit the four bottom tabs (categories, recurring, reports, members,
/// settings), plus switching between companies and back to personal mode. Items
/// whose screens ship in later phases (recurring, reports) show a "coming soon"
/// hint instead of a dead end.
class CompanyDrawer extends ConsumerWidget {
  const CompanyDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final company = ref.watch(activeCompanyProvider);
    final companies =
        ref.watch(myCompaniesProvider).asData?.value ?? const <Company>[];
    final activeId = ref.watch(activeContextProvider).companyId;
    final scheme = Theme.of(context).colorScheme;

    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _Header(company: company),
            const SizedBox(height: AppSpacing.xs),
            _NavTile(
              icon: Icons.smart_toy_rounded,
              label: l10n.companyAssistant,
              onTap: () => _push(context, const CompanyAssistantScreen()),
            ),
            _NavTile(
              icon: Icons.category_rounded,
              label: l10n.companyCategories,
              onTap: () => _push(context, const CompanyCategoriesScreen()),
            ),
            _NavTile(
              icon: Icons.autorenew_rounded,
              label: l10n.companyRecurring,
              onTap: () => _push(context, const CompanyRecurringScreen()),
            ),
            _NavTile(
              icon: Icons.bar_chart_rounded,
              label: l10n.companyReports,
              onTap: () => _push(context, const CompanyReportsScreen()),
            ),
            _NavTile(
              icon: Icons.groups_rounded,
              label: l10n.companyMembers,
              // CompanyMembersScreen renders a bare ListView (it is normally a
              // tab body inside the shell's Scaffold). Pushed as a route it has
              // no Material ancestor, so wrap it in a Scaffold + AppBar here.
              onTap: () => _push(
                context,
                Scaffold(
                  appBar: AppBar(title: Text(l10n.companyMembers)),
                  body: const CompanyMembersScreen(),
                ),
              ),
            ),
            _NavTile(
              icon: Icons.settings_rounded,
              label: l10n.companySettings,
              onTap: () => _push(context, const CompanySettingsScreen()),
            ),
            const Divider(),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.xs),
              child: Text(
                l10n.companySwitchCompany,
                style: Theme.of(context)
                    .textTheme
                    .labelMedium
                    ?.copyWith(color: scheme.onSurfaceVariant),
              ),
            ),
            for (final c in companies)
              ListTile(
                leading: const Icon(Icons.business_center_rounded),
                title: Text(c.name),
                trailing: c.id == activeId
                    ? const Icon(Icons.check_rounded, color: AppColors.income)
                    : null,
                onTap: () {
                  ref.read(activeContextProvider.notifier).setCompany(c.id);
                  Navigator.of(context).pop();
                },
              ),
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: Text(l10n.companyPersonal),
              onTap: () {
                ref.read(activeContextProvider.notifier).setPersonal();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  /// Closes the drawer, then pushes [screen]. Popping first keeps the drawer
  /// from lingering under the pushed route.
  void _push(BuildContext context, Widget screen) {
    Navigator.of(context).pop();
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.company});

  final Company? company;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final regime = switch (company?.taxRegime ?? TaxRegime.none) {
      TaxRegime.mei => l10n.companyRegimeMei,
      TaxRegime.simples => l10n.companyRegimeSimples,
      TaxRegime.none => l10n.companyRegimeNone,
    };
    return Container(
      width: double.infinity,
      color: scheme.surfaceContainerHighest,
      padding: const EdgeInsets.fromLTRB(
          AppSpacing.md, AppSpacing.lg, AppSpacing.md, AppSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: scheme.primary,
                foregroundColor: scheme.onPrimary,
                child: const Icon(Icons.business_center_rounded),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  company?.name ?? '',
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(regime, style: Theme.of(context).textTheme.bodySmall),
          if (company?.cnpj case final cnpj? when cnpj.isNotEmpty)
            Text(cnpj, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: onTap,
    );
  }
}
