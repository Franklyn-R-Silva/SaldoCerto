// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/session/app_context.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/money_field.dart';
import '../data/company_repository.dart';
import '../domain/company_member.dart';
import 'company_providers.dart';

/// Roster of the active company, invited via share-a-code. Owners/admins can
/// generate invite codes; non-owners can leave.
final companyMembersProvider = FutureProvider<List<CompanyMemberDetail>>((ref) {
  ref.watch(authUserIdProvider);
  final cid = ref.watch(activeContextProvider).companyId;
  if (cid == null) return Future.value(const []);
  return ref.watch(companyRepositoryProvider).fetchMembersDetailed(cid);
});

final companyMyRoleProvider = FutureProvider<CompanyRole?>((ref) {
  ref.watch(authUserIdProvider);
  final cid = ref.watch(activeContextProvider).companyId;
  if (cid == null) return Future.value(null);
  return ref.watch(companyRepositoryProvider).myRole(cid);
});

String roleLabel(AppLocalizations l10n, CompanyRole role) => switch (role) {
      CompanyRole.owner => l10n.companyRoleOwner,
      CompanyRole.admin => l10n.companyRoleAdmin,
      CompanyRole.financeiro => l10n.companyRoleFinanceiro,
      CompanyRole.gestor => l10n.companyRoleGestor,
      CompanyRole.member => l10n.companyRoleMember,
    };

/// Roles an admin may assign. `owner` is absent on purpose: the `members
/// updated by admins` policy (0040) rejects any write touching an owner row, so
/// offering it here would only produce a failed request.
const _assignableRoles = <CompanyRole>[
  CompanyRole.admin,
  CompanyRole.financeiro,
  CompanyRole.gestor,
  CompanyRole.member,
];

class CompanyMembersScreen extends ConsumerWidget {
  const CompanyMembersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final membersAsync = ref.watch(companyMembersProvider);
    final myRole = ref.watch(companyMyRoleProvider).asData?.value;
    final myUid = ref.watch(authUserIdProvider);

    return AsyncValueView<List<CompanyMemberDetail>>(
      value: membersAsync,
      onRetry: () => ref.invalidate(companyMembersProvider),
      data: (members) => ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(l10n.companyMembersTitle,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          for (final m in members)
            ListTile(
              leading: const Icon(Icons.person_rounded),
              title: Text(m.email.isEmpty ? roleLabel(l10n, m.role) : m.email),
              subtitle:
                  m.email.isEmpty ? null : Text(_memberSubtitle(ref, l10n, m)),
              // The owner row is deliberately not editable — the RLS policy
              // refuses it, so opening the editor would only lead to an error.
              onTap: (myRole?.canManageMembers ?? false) &&
                      m.role != CompanyRole.owner
                  ? () => _editMember(context, ref, m, members)
                  : null,
              trailing: m.userId == myUid
                  ? Text(l10n.companyYou,
                      style: Theme.of(context).textTheme.bodySmall)
                  : null,
            ),
          const SizedBox(height: AppSpacing.md),
          if (myRole != null && myRole.canManageMembers) ...[
            FilledButton.icon(
              onPressed: () => _inviteByEmail(context, ref),
              icon: const Icon(Icons.mail_outline_rounded),
              label: Text(l10n.companyInviteByEmail),
            ),
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => _generateInvite(context, ref),
              icon: const Icon(Icons.person_add_rounded),
              label: Text(l10n.companyGenerateInvite),
            ),
          ],
          if (myRole != null && myRole != CompanyRole.owner) ...[
            const SizedBox(height: AppSpacing.sm),
            OutlinedButton.icon(
              onPressed: () => _leave(context, ref),
              icon: const Icon(Icons.logout_rounded, color: AppColors.expense),
              label: Text(l10n.companyLeave,
                  style: const TextStyle(color: AppColors.expense)),
            ),
          ],
        ],
      ),
    );
  }

  /// Role, plus whatever else is actually configured — a company that never
  /// turned on the hierarchy shows just the role, exactly as before.
  String _memberSubtitle(
      WidgetRef ref, AppLocalizations l10n, CompanyMemberDetail m) {
    final parts = <String>[roleLabel(l10n, m.role)];
    final centre = ref.watch(costCenterByIdProvider(m.costCenterId));
    if (centre != null) parts.add(centre.label);
    final limit = m.approvalLimit;
    if (limit != null) parts.add(Formatters.money(limit));
    return parts.join(' · ');
  }

  Future<void> _editMember(
    BuildContext context,
    WidgetRef ref,
    CompanyMemberDetail member,
    List<CompanyMemberDetail> roster,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius:
            BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
      ),
      builder: (_) => _MemberEditor(member: member, roster: roster),
    );
  }

  Future<void> _generateInvite(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final cid = ref.read(activeContextProvider).companyId;
    if (cid == null) return;
    try {
      final code = await ref
          .read(companyRepositoryProvider)
          .createInvite(cid, CompanyRole.member);
      if (!context.mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(l10n.companyInviteCodeTitle),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SelectableText(code,
                  style: Theme.of(dialogContext)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(
                          fontWeight: FontWeight.w700, letterSpacing: 2)),
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.companyInviteCodeHint,
                  style: Theme.of(dialogContext).textTheme.bodySmall),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: code));
                if (dialogContext.mounted) {
                  Navigator.of(dialogContext).pop();
                }
                if (context.mounted) {
                  showSuccessSnackBar(context, l10n.companyCodeCopied);
                }
              },
              child: Text(l10n.companyCopyCode),
            ),
          ],
        ),
      );
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
    }
  }

  Future<void> _inviteByEmail(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final cid = ref.read(activeContextProvider).companyId;
    if (cid == null) return;
    final controller = TextEditingController();
    final email = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.companyInviteByEmail),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.emailAddress,
          decoration: InputDecoration(labelText: l10n.companyInviteEmailLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.companyJoin),
          ),
        ],
      ),
    );
    controller.dispose();
    if (email == null || !email.contains('@')) return;
    try {
      final result =
          await ref.read(companyRepositoryProvider).inviteByEmail(
                cid,
                email,
                CompanyRole.member,
              );
      if (!context.mounted) return;
      if (result.emailSent) {
        showSuccessSnackBar(context, l10n.companyInviteSent);
      } else {
        // E-mail provider not configured / failed: show the code to share.
        await showDialog<void>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.companyInviteCodeTitle),
            content: SelectableText(result.code,
                style: Theme.of(dialogContext).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700, letterSpacing: 2)),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(),
                child: Text(l10n.cancel),
              ),
            ],
          ),
        );
      }
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
    }
  }

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final cid = ref.read(activeContextProvider).companyId;
    if (cid == null) return;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.companyLeaveConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.companyLeave),
          ),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await ref.read(companyRepositoryProvider).leaveCompany(cid);
      ref.read(activeContextProvider.notifier).setPersonal();
      ref.invalidate(companyMembersProvider);
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
    }
  }
}

/// Editor for one roster row: the member's role, who approves for them, where
/// they are booked, and how much they may approve.
///
/// Everything here is also enforced server-side — the `members updated by
/// admins` policy authorises the write, and `can_approve_company_tx` re-reads
/// the limit at decision time. The form is convenience, not the control.
class _MemberEditor extends ConsumerStatefulWidget {
  const _MemberEditor({required this.member, required this.roster});

  final CompanyMemberDetail member;
  final List<CompanyMemberDetail> roster;

  @override
  ConsumerState<_MemberEditor> createState() => _MemberEditorState();
}

class _MemberEditorState extends ConsumerState<_MemberEditor> {
  late CompanyRole _role = widget.member.role;
  late String? _managerId = widget.member.managerId;
  late String? _costCenterId = widget.member.costCenterId;
  late final TextEditingController _limit = TextEditingController(
    text: switch (widget.member.approvalLimit) {
      final double v => v.toStringAsFixed(2).replaceAll('.', ','),
      _ => '',
    },
  );
  bool _saving = false;

  @override
  void dispose() {
    _limit.dispose();
    super.dispose();
  }

  /// Who may be picked as this person's approver: anyone else on the roster
  /// whose role can approve at all.
  List<CompanyMemberDetail> get _possibleManagers => [
        for (final m in widget.roster)
          if (m.userId != widget.member.userId && m.role.canApprove) m,
      ];

  Future<void> _submit() async {
    if (_saving) return;
    final companyId = ref.read(activeContextProvider).companyId;
    if (companyId == null) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      await ref.read(companyRepositoryProvider).updateMember(
            companyId: companyId,
            userId: widget.member.userId,
            role: _role,
            managerId: _managerId,
            costCenterId: _costCenterId,
            // An empty field means "no ceiling", which is a real value here —
            // parseAmount returning null is exactly what we want to persist.
            approvalLimit: Formatters.parseAmount(_limit.text),
          );
      ref.invalidate(companyMembersProvider);
      if (!mounted) return;
      // Snackbar before the pop: after the route is gone this context is
      // deactivated and ScaffoldMessenger.of would throw.
      showSuccessSnackBar(context, l10n.companyMemberSaved);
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
    final centres = ref.watch(activeCostCentersProvider);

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
            widget.member.email.isEmpty
                ? l10n.companyMemberEditTitle
                : widget.member.email,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<CompanyRole>(
            initialValue: _role,
            decoration:
                InputDecoration(labelText: l10n.companyMemberRoleLabel),
            items: [
              for (final r in _assignableRoles)
                DropdownMenuItem(value: r, child: Text(roleLabel(l10n, r))),
            ],
            onChanged: (v) => setState(() => _role = v ?? _role),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String?>(
            initialValue: _managerId,
            decoration:
                InputDecoration(labelText: l10n.companyMemberManagerLabel),
            items: [
              DropdownMenuItem(
                  value: null, child: Text(l10n.companyMemberManagerNone)),
              for (final m in _possibleManagers)
                DropdownMenuItem(
                  value: m.userId,
                  child: Text(m.email.isEmpty ? roleLabel(l10n, m.role) : m.email),
                ),
            ],
            onChanged: (v) => setState(() => _managerId = v),
          ),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String?>(
            initialValue: _costCenterId,
            decoration:
                InputDecoration(labelText: l10n.companyMemberCostCenterLabel),
            items: [
              DropdownMenuItem(
                  value: null, child: Text(l10n.companyCostCenterNone)),
              for (final c in centres)
                DropdownMenuItem(value: c.id, child: Text(c.label)),
            ],
            onChanged: (v) => setState(() => _costCenterId = v),
          ),
          const SizedBox(height: AppSpacing.md),
          MoneyField(
            controller: _limit,
            label: l10n.companyMemberApprovalLimitLabel,
            hint: l10n.companyMemberApprovalLimitHint,
          ),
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

/// Sheet to join a company by entering a shared invite code.
Future<void> showJoinCompanySheet(BuildContext context, WidgetRef ref) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _JoinCompanyForm(),
  );
}

class _JoinCompanyForm extends ConsumerStatefulWidget {
  const _JoinCompanyForm();

  @override
  ConsumerState<_JoinCompanyForm> createState() => _JoinCompanyFormState();
}

class _JoinCompanyFormState extends ConsumerState<_JoinCompanyForm> {
  final _code = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _code.text.trim();
    if (code.isEmpty || _saving) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _saving = true);
    try {
      final id = await ref.read(companyRepositoryProvider).redeemInvite(code);
      ref.invalidate(companyMembersProvider);
      ref.read(activeContextProvider.notifier).setCompany(id);
      if (!mounted) return;
      Navigator.of(context).pop();
      showSuccessSnackBar(context, l10n.companyJoined);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, l10n.companyInviteInvalid);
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
          Text(l10n.companyJoinTitle,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _code,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: l10n.companyJoinCodeLabel),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.companyJoin),
          ),
        ],
      ),
    );
  }
}
