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
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../data/company_repository.dart';
import '../domain/company_member.dart';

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
      CompanyRole.member => l10n.companyRoleMember,
    };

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
              subtitle: m.email.isEmpty ? null : Text(roleLabel(l10n, m.role)),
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
