// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/password_field.dart';
import 'package:saldocerto/l10n/app_localizations.dart';
import '../data/auth_repository.dart';
import 'auth_controller.dart';
import 'widgets/auth_scaffold.dart';

class SignupScreen extends ConsumerStatefulWidget {
  const SignupScreen({super.key});

  @override
  ConsumerState<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final ok = await ref.read(authControllerProvider.notifier).signUp(
          _email.text.trim(),
          _password.text,
          _name.text.trim(),
        );
    if (!ok || !mounted) return;

    // If email confirmation is enabled, no session is created yet.
    final signedIn = ref.read(authRepositoryProvider).currentUser != null;
    if (!signedIn) {
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(
            content: Text(l10n.authAccountCreatedConfirmEmail)));
      context.pop();
    }
    // Otherwise the router redirect takes the user into the app.
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(authControllerProvider);
    final loading = state.isLoading;

    ref.listen(authControllerProvider, (_, next) {
      if (next.hasError) {
        showErrorSnackBar(context, localizeError(context, next.error!));
      }
    });

    return AuthScaffold(
      title: l10n.authSignupTitle,
      subtitle: l10n.authSignupSubtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              autofillHints: const [AutofillHints.name],
              decoration: InputDecoration(labelText: l10n.authNameLabel),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? l10n.authNameRequired
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: l10n.authEmailLabel),
              validator: (v) {
                final value = v?.trim() ?? '';
                if (value.isEmpty) return l10n.authEmailRequired;
                // Reject near-misses like `a@`, `@b.c`, `a@b` that the old
                // contains('@')/contains('.') check let through.
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value)) {
                  return l10n.authEmailInvalid;
                }
                return null;
              },
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              controller: _password,
              labelText: l10n.authPasswordLabel,
              helperText: l10n.authPasswordMinHelper,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.next,
              validator: (v) => (v == null || v.length < 6)
                  ? l10n.authPasswordMinLength
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              controller: _confirmPassword,
              labelText: l10n.authConfirmPasswordLabel,
              autofillHints: const [AutofillHints.newPassword],
              textInputAction: TextInputAction.done,
              validator: (v) {
                if (v == null || v.isEmpty) {
                  return l10n.authConfirmPasswordRequired;
                }
                if (v != _password.text) return l10n.authPasswordsDontMatch;
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: loading ? null : _submit,
              child: loading
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(l10n.authSignUp),
            ),
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed: loading ? null : () => context.pop(),
              child: Text(l10n.authAlreadyHaveAccount),
            ),
          ],
        ),
      ),
    );
  }
}
