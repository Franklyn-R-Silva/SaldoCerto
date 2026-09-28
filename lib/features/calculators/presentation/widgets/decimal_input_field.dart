// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A numeric, non-money field (pack size, km/l, liters) for the live
/// calculators: decimal keyboard straight away, digits and pt-BR separators
/// only, and a length cap so a runaway paste can't overflow to infinity.
/// Parsing stays in the ViewModel (`Formatters.parseAmount`), like money.
class DecimalInputField extends StatelessWidget {
  const DecimalInputField({
    super.key,
    required this.controller,
    required this.label,
    this.suffixText,
    this.helperText,
    this.errorText,
    this.onChanged,
    this.onFieldSubmitted,
    this.focusNode,
    this.textInputAction,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String label;

  /// Unit shown after the value ("kg", "km/l", "L").
  final String? suffixText;
  final String? helperText;
  final String? errorText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      autofocus: autofocus,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: textInputAction,
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d.,]')), LengthLimitingTextInputFormatter(12)],
      onChanged: onChanged,
      onSubmitted: onFieldSubmitted,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffixText,
        helperText: helperText,
        errorText: errorText,
      ),
    );
  }
}
