// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/router/app_router.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/config/env.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/password_field.dart';
import 'auth_controller.dart';
import 'password_reset.dart';
import 'widgets/auth_scaffold.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await ref.read(authControllerProvider.notifier).signIn(
          _email.text.trim(),
          _password.text,
        );
    // Success navigation is handled by the router's auth redirect.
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
      title: l10n.authWelcomeBack,
      subtitle: l10n.authLoginSubtitle,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              decoration: InputDecoration(labelText: l10n.authEmailLabel),
              validator: (v) => _validateEmail(v, l10n),
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(
              controller: _password,
              labelText: l10n.authPasswordLabel,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              validator: (v) =>
                  (v == null || v.isEmpty) ? l10n.authPasswordRequired : null,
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
                  : Text(l10n.authSignIn),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed:
                    loading ? null : () => showForgotPasswordSheet(context),
                child: Text(l10n.authForgotPassword),
              ),
            ),
            if (Env.isGoogleConfigured) ...[
              const SizedBox(height: AppSpacing.md),
              OutlinedButton.icon(
                onPressed: loading
                    ? null
                    : () => ref
                        .read(authControllerProvider.notifier)
                        .signInWithGoogle(),
                icon: const Icon(Icons.g_mobiledata, size: 28),
                label: Text(l10n.authContinueWithGoogle),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            TextButton(
              onPressed:
                  loading ? null : () => context.push(AppRoutes.signup),
              child: Text(l10n.authNoAccountSignUp),
            ),
          ],
        ),
      ),
    );
  }
}

/// A pragmatic email shape: non-space local part, a single `@`, a dotted
/// domain. Rejects the near-misses the old `contains('@') && contains('.')`
/// check let through (`a@`, `@b.c`, `a@b`), without over-engineering RFC 5322.
final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

String? _validateEmail(String? value, AppLocalizations l10n) {
  final v = value?.trim() ?? '';
  if (v.isEmpty) return l10n.authEmailRequired;
  if (!_emailPattern.hasMatch(v)) return l10n.authEmailInvalid;
  return null;
}
