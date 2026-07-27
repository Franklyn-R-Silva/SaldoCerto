// Dart imports:
import 'dart:ui';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';

/// Resolves an [AppLocalizations] instance *outside* the widget tree — used by
/// notifications scheduled from a provider, where there is no `BuildContext`.
///
/// Prefers [selected] (the user's chosen locale); otherwise follows the system
/// locale, falling back to pt when neither is supported.
AppLocalizations resolveL10n(Locale? selected) {
  const supported = AppLocalizations.supportedLocales;
  bool isSupported(Locale l) => supported.any((s) => s.languageCode == l.languageCode);

  final Locale locale;
  if (selected != null && isSupported(selected)) {
    locale = Locale(selected.languageCode);
  } else {
    final system = PlatformDispatcher.instance.locale;
    locale = isSupported(system) ? Locale(system.languageCode) : const Locale('pt');
  }
  return lookupAppLocalizations(locale);
}
