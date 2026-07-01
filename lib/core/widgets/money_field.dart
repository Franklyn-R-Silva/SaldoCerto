// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Project imports:
import '../formatting/formatters.dart';

/// A text field for monetary input. Accepts pt-BR style amounts (`1.234,56`)
/// and validates that a positive value was entered.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.controller,
    this.label = 'Valor',
    this.validator,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;
  final String? Function(String?)? validator;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [
        FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')),
      ],
      decoration: InputDecoration(
        labelText: label,
        prefixText: r'R$ ',
      ),
      validator: validator ??
          (value) {
            final parsed = Formatters.parseAmount(value ?? '');
            if (parsed == null || parsed <= 0) {
              return 'Informe um valor válido';
            }
            return null;
          },
    );
  }
}

/// Shows a floating error SnackBar with a consistent look.
void showErrorSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.errorContainer,
      ),
    );
}
