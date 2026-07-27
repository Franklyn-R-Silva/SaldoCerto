// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/core/session/app_context.dart';
import 'package:saldocerto/core/widgets/app_drawer.dart';
import 'package:saldocerto/core/widgets/drawer/drawer_model.dart';
import 'package:saldocerto/features/company/application/company_providers.dart';
import 'package:saldocerto/features/company/domain/models/company.dart';
import 'package:saldocerto/features/company/presentation/screens/company_approvals_screen.dart';
import 'package:saldocerto/features/company/presentation/screens/company_assistant_screen.dart';
import 'package:saldocerto/features/company/presentation/screens/company_categories_screen.dart';
import 'package:saldocerto/features/company/presentation/screens/company_cost_centers_screen.dart';
import 'package:saldocerto/features/company/presentation/screens/company_members_screen.dart';
import 'package:saldocerto/features/company/presentation/screens/company_recurring_screen.dart';
import 'package:saldocerto/features/company/presentation/screens/company_reports_screen.dart';
import 'package:saldocerto/features/company/presentation/screens/company_settings_screen.dart';
import 'package:saldocerto/features/company/presentation/widgets/company_avatar.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// The company-mode navigation drawer. It is the SAME [AppDrawer] chrome the
/// personal app uses (collapsible rail, search, header, footer with dark-mode /
/// logout / version) — only the menu destinations differ — so switching between
/// personal and company modes shows no visible difference in the drawer itself.
class CompanyDrawer extends StatelessWidget {
  const CompanyDrawer({super.key});

  @override
  Widget build(BuildContext context) =>
      const AppDrawer(sectionsBuilder: buildCompanyDrawerSections, headerBuilder: buildCompanyDrawerHeader);
}

/// Closes the drawer, then pushes [page] — the company mirror of the personal
/// drawer's `_open`.
void _open(BuildContext context, Widget page) {
  Navigator.pop(context);
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

/// Distinct from the personal `user_profile_avatar` tag: two Heroes sharing a
/// tag in the same navigator throw during a route transition.
const _kCompanyHeroTag = 'company_logo_avatar';

/// The company drawer's identity block: the company's logo, name and CNPJ where
/// the personal drawer shows the user's photo, name and e-mail. Tapping it opens
/// the company's cadastro, mirroring "tap the name to edit it" in personal mode.
///
/// The subtitle falls back down the cadastro (CNPJ → e-mail → telefone →
/// regime) so the line is only blank for a company with nothing filled in yet.
DrawerHeaderData buildCompanyDrawerHeader(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
  final company = ref.watch(activeCompanyProvider);
  if (company == null) {
    // Before the company list resolves (cold start / offline pull) there is no
    // identity to show yet; keep the app's own name rather than flashing the
    // previous mode's user.
    return DrawerHeaderData(
      heroTag: _kCompanyHeroTag,
      avatar: (radius) => CompanyAvatar(name: '', radius: radius, showBorder: true),
      title: 'SaldoCerto',
    );
  }

  return DrawerHeaderData(
    heroTag: _kCompanyHeroTag,
    avatar: (radius) => CompanyAvatar.of(company, radius: radius, showBorder: true),
    title: company.name,
    subtitle: _companySubtitle(company, l10n),
    onTap: () => _open(context, const CompanySettingsScreen()),
  );
}

String _companySubtitle(Company company, AppLocalizations l10n) {
  final cnpj = company.cnpj?.trim() ?? '';
  if (cnpj.isNotEmpty) return Formatters.cnpj(cnpj);
  final email = company.email?.trim() ?? '';
  if (email.isNotEmpty) return email;
  final phone = company.phone?.trim() ?? '';
  if (phone.isNotEmpty) return Formatters.phone(phone);
  return switch (company.taxRegime) {
    TaxRegime.mei => l10n.companyRegimeMei,
    TaxRegime.simples => l10n.companyRegimeSimples,
    TaxRegime.none => '',
  };
}

/// The company drawer's destinations, in the same [DrawerEntry] model as the
/// personal [buildDrawerSections], so [AppDrawer] renders them identically
/// (sections, links, expandable group, selected pill, rail flyouts, search).
List<DrawerEntry> buildCompanyDrawerSections(BuildContext context, WidgetRef ref, AppLocalizations l10n) {
  final companies = ref.watch(myCompaniesProvider).asData?.value ?? const <Company>[];
  final activeId = ref.watch(activeContextProvider).companyId;

  return [
    DrawerSection(l10n.companyTabManage),
    DrawerLink(
      id: 'company_assistant',
      icon: Icons.smart_toy_rounded,
      label: l10n.companyAssistant,
      onOpen: (c) => _open(c, const CompanyAssistantScreen()),
    ),
    DrawerLink(
      id: 'company_approvals',
      icon: Icons.fact_check_outlined,
      label: l10n.companyApprovalsTitle,
      // Count badges hide themselves at 0, so a company that never turned on
      // the hierarchy sees a plain entry.
      badge: DrawerBadge.count(ref.watch(companyPendingApprovalCountProvider)),
      onOpen: (c) => _open(c, const CompanyApprovalsScreen()),
    ),
    DrawerLink(
      id: 'company_categories',
      icon: Icons.category_rounded,
      label: l10n.companyCategories,
      onOpen: (c) => _open(c, const CompanyCategoriesScreen()),
    ),
    DrawerLink(
      id: 'company_cost_centers',
      icon: Icons.account_tree_outlined,
      label: l10n.companyCostCentersTitle,
      onOpen: (c) => _open(c, const CompanyCostCentersScreen()),
    ),
    DrawerLink(
      id: 'company_recurring',
      icon: Icons.autorenew_rounded,
      label: l10n.companyRecurring,
      onOpen: (c) => _open(c, const CompanyRecurringScreen()),
    ),
    DrawerLink(
      id: 'company_members',
      icon: Icons.groups_rounded,
      label: l10n.companyMembers,
      // CompanyMembersScreen is a bare ListView (normally a tab body inside the
      // shell Scaffold); pushed as a route it needs its own Scaffold + AppBar.
      onOpen: (c) => _open(
        c,
        Scaffold(
          appBar: AppBar(title: Text(l10n.companyMembers)),
          body: const CompanyMembersScreen(),
        ),
      ),
    ),
    DrawerSection(l10n.drawerSectionAnalysis),
    DrawerLink(
      id: 'company_reports',
      icon: Icons.bar_chart_rounded,
      label: l10n.companyReports,
      onOpen: (c) => _open(c, const CompanyReportsScreen()),
    ),
    DrawerSection(l10n.drawerSectionApp),
    DrawerLink(
      id: 'company_settings',
      icon: Icons.settings_outlined,
      label: l10n.companySettings,
      onOpen: (c) => _open(c, const CompanySettingsScreen()),
    ),
    DrawerGroup(
      id: 'company_switch',
      icon: Icons.swap_horiz_rounded,
      label: l10n.companySwitchCompany,
      children: [
        for (final co in companies)
          DrawerLink(
            id: 'company_ctx_${co.id}',
            icon: co.id == activeId ? Icons.check_rounded : Icons.business_center_rounded,
            label: co.name,
            onOpen: (c) {
              ref.read(activeContextProvider.notifier).setCompany(co.id);
              Navigator.pop(c);
            },
          ),
        DrawerLink(
          id: 'company_ctx_personal',
          icon: Icons.person_rounded,
          label: l10n.companyPersonal,
          onOpen: (c) {
            ref.read(activeContextProvider.notifier).setPersonal();
            Navigator.pop(c);
          },
        ),
      ],
    ),
  ];
}
