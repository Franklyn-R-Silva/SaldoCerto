// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

export 'app_snackbar.dart';

/// A text field for monetary input. Accepts pt-BR style amounts (`1.234,56`)
/// and validates that a positive value was entered.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.label,
    this.hint,
    this.validator,
    this.autofocus = false,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String? label;
  final String? hint;
  final String? Function(String?)? validator;
  final bool autofocus;

  /// Optional trailing widget (e.g. an [InfoHint] explaining the field).
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final effectiveLabel = (label == null || label == 'Valor') ? l10n.txAmount : label;

    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]'))],
      decoration: InputDecoration(
        labelText: effectiveLabel,
        hintText: hint,
        prefixText: '${Formatters.currency.symbol} ',
        suffixIcon: suffixIcon,
      ),
      validator:
          validator ??
          (value) {
            final parsed = Formatters.parseAmount(value ?? '');
            if (parsed == null || parsed <= 0) {
              return l10n.txAmountPositive;
            }
            return null;
          },
    );
  }
}
