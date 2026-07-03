// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/locale_provider.dart';
import '../../../core/formatting/currency.dart';
import '../../../core/formatting/currency_provider.dart';
import '../../../l10n/app_localizations.dart';
import 'settings_widgets.dart';

/// Localized picker label for a currency, e.g. "Real (R$)" / "US Dollar (US$)".
String _currencyLabel(AppLocalizations l10n, AppCurrency c) {
  final name = switch (c.code) {
    'USD' => l10n.currencyDollarName,
    'EUR' => l10n.currencyEuroName,
    'GBP' => l10n.currencyPoundName,
    _ => l10n.currencyRealName,
  };
  return '$name (${c.symbol})';
}

/// Region sub-page: app language and the currency used to display amounts.
/// Uses inline selection lists (larger touch targets than dropdowns).
class RegionSettingsScreen extends ConsumerWidget {
  const RegionSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currency = ref.watch(currencyProvider);
    final locale = ref.watch(localeProvider);

    return SettingsSubScreen(
      title: l10n.settingsRegionTitle,
      children: [
        SettingsSectionHeader(l10n.settingsLanguageSection),
        SettingsGroupCard(
          children: [
            RadioGroup<String>(
              groupValue: locale?.languageCode ?? 'system',
              onChanged: (code) {
                final loc = (code == null || code == 'system')
                    ? null
                    : Locale(code);
                unawaited(ref.read(localeProvider.notifier).setLocale(loc));
              },
              child: Column(
                children: [
                  _RadioRow(
                      value: 'system', label: l10n.settingsLanguageSystem),
                  const Divider(height: 1),
                  const _RadioRow(value: 'pt', label: 'Português'),
                  const Divider(height: 1),
                  const _RadioRow(value: 'en', label: 'English'),
                  const Divider(height: 1),
                  const _RadioRow(value: 'es', label: 'Español'),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        SettingsSectionHeader(l10n.settingsCurrencySection),
        SettingsGroupCard(
          children: [
            RadioGroup<String>(
              groupValue: currency.code,
              onChanged: (code) {
                if (code != null) {
                  unawaited(ref
                      .read(currencyProvider.notifier)
                      .setCurrency(AppCurrency.fromCode(code)));
                }
              },
              child: Column(
                children: [
                  for (var i = 0; i < AppCurrency.all.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    _RadioRow(
                      value: AppCurrency.all[i].code,
                      label: _currencyLabel(l10n, AppCurrency.all[i]),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RadioRow extends StatelessWidget {
  const _RadioRow({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return RadioListTile<String>(
      value: value,
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
    );
  }
}
