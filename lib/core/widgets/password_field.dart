// Flutter imports:
import 'package:flutter/material.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';

/// A password [TextFormField] with a built-in show/hide ("eye") toggle.
///
/// Owns its own obscure state so every password entry point (login, signup,
/// reset) gets the same reveal affordance without duplicating the toggle logic.
/// The toggle button carries a localized tooltip/semantic label for a11y.
class PasswordField extends StatefulWidget {
  const PasswordField({
    super.key,
    required this.controller,
    required this.labelText,
    this.helperText,
    this.validator,
    this.autofillHints,
    this.textInputAction,
    this.onFieldSubmitted,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String labelText;
  final String? helperText;
  final String? Function(String?)? validator;
  final Iterable<String>? autofillHints;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onFieldSubmitted;
  final bool autofocus;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscured = true;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tooltip =
        _obscured ? l10n.authShowPassword : l10n.authHidePassword;

    return TextFormField(
      controller: widget.controller,
      obscureText: _obscured,
      autofocus: widget.autofocus,
      autofillHints: widget.autofillHints,
      textInputAction: widget.textInputAction,
      onFieldSubmitted: widget.onFieldSubmitted,
      validator: widget.validator,
      decoration: InputDecoration(
        labelText: widget.labelText,
        helperText: widget.helperText,
        suffixIcon: IconButton(
          icon: Icon(
            _obscured
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
          ),
          tooltip: tooltip,
          onPressed: () => setState(() => _obscured = !_obscured),
        ),
      ),
    );
  }
}
