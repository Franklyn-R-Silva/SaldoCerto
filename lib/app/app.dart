// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/locale_provider.dart';
import 'package:saldocerto/app/router/app_router.dart';
import 'package:saldocerto/app/theme/accent_color_provider.dart';
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/app/theme/theme_mode_provider.dart';
import 'package:saldocerto/core/formatting/currency_provider.dart';
import 'package:saldocerto/core/security/lock_gate.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

class SaldoCertoApp extends ConsumerWidget {
  const SaldoCertoApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    // Watch the currency so a change reformats every `Formatters.money` in the
    // tree (the provider keeps the static Formatters currency in sync).
    ref.watch(currencyProvider);
    final accent = ref.watch(accentColorProvider);
    return MaterialApp.router(
      title: 'SaldoCerto',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(seed: accent),
      darkTheme: AppTheme.dark(seed: accent),
      themeMode: ref.watch(themeModeProvider),
      routerConfig: router,
      // Above the router so the lock also covers login/onboarding; inside
      // MaterialApp so Theme/MediaQuery/Localizations are in scope.
      builder: (context, child) => LockGate(child: child ?? const SizedBox.shrink()),
      // `null` locale follows the system language (among the supported ones).
      locale: ref.watch(localeProvider),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
