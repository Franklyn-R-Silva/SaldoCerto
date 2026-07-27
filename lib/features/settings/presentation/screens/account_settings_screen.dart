// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/core/widgets/app_snackbar.dart';
import 'package:saldocerto/features/auth/data/auth_repository.dart';
import 'package:saldocerto/features/auth/presentation/widgets/password_reset.dart';
import 'package:saldocerto/features/settings/presentation/widgets/settings_widgets.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Account sub-page: change password (only for email/password accounts) and
/// permanently delete the account.
class AccountSettingsScreen extends ConsumerWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final email = ref.watch(currentUserProvider)?.email ?? '';
    final canChangePassword = ref.watch(canChangePasswordProvider);

    return SettingsSubScreen(
      title: l10n.settingsAccountSection,
      children: [
        if (email.isNotEmpty) ...[
          SettingsTile(icon: Icons.alternate_email_rounded, title: email),
          const SizedBox(height: 8),
        ],
        if (canChangePassword)
          SettingsTile(
            icon: Icons.lock_outline_rounded,
            title: l10n.settingsChangePassword,
            subtitle: l10n.settingsChangePasswordDesc,
            onTap: () => showUpdatePasswordSheet(context, dismissible: true),
          )
        else
          // Google-only accounts have no app-managed password.
          SettingsTile(
            icon: Icons.info_outline_rounded,
            title: l10n.settingsPasswordGoogleTitle,
            subtitle: l10n.settingsPasswordGoogleDesc,
          ),
        const SizedBox(height: 8),
        SettingsTile(
          icon: Icons.delete_forever_rounded,
          title: l10n.settingsDeleteAccount,
          subtitle: l10n.settingsDeleteAccountDesc,
          danger: true,
          onTap: () => _confirmDeleteAccount(context, ref),
        ),
      ],
    );
  }
}

/// Two-step destructive confirmation, then permanently deletes the account via
/// [AuthRepository.deleteAccount]. On success the auth-state change makes the
/// router redirect back to login.
Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
  final scheme = Theme.of(context).colorScheme;
  final l10n = AppLocalizations.of(context);

  final step1 = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: Icon(Icons.warning_amber_rounded, color: scheme.error),
      title: Text(l10n.deleteAccountTitle),
      content: Text(l10n.deleteAccountWarning),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.commonCancel)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.commonContinue),
        ),
      ],
    ),
  );
  if (step1 != true || !context.mounted) return;

  final step2 = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(l10n.deleteAccountConfirmTitle),
      content: Text(l10n.deleteAccountConfirmBody),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l10n.commonBack)),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: scheme.error),
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(l10n.deleteAccountFinal),
        ),
      ],
    ),
  );
  if (step2 != true || !context.mounted) return;

  // Capture the navigator before the await: on success the router redirects to
  // login and may unmount `context`, which would leave the (non-dismissible)
  // spinner stuck over the login screen if we relied on `context.mounted`.
  final rootNavigator = Navigator.of(context, rootNavigator: true);

  // Blocking spinner while the RPC runs.
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    ),
  );

  try {
    await ref.read(authRepositoryProvider).deleteAccount();
  } catch (e) {
    if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
  } finally {
    // Always dismiss the spinner, whatever the redirect timing.
    if (rootNavigator.canPop()) rootNavigator.pop();
  }
}
