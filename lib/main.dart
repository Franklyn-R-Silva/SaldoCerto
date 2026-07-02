// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'app/app.dart';
import 'core/config/env.dart';
import 'core/logging/app_logger.dart';
import 'core/notifications/notification_service.dart';
import 'l10n/app_localizations.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Carrega o arquivo .env contendo SUPABASE_URL e SUPABASE_ANON_KEY.
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    log.w('Arquivo .env não encontrado.');
  }

  // pt-BR date symbols for intl formatting.
  await initializeDateFormatting('pt_BR');

  // Local notifications (no-op on web).
  await NotificationService.instance.init();

  if (!Env.isConfigured) {
    log.e('Configuração ausente: verifique seu arquivo .env com SUPABASE_URL e SUPABASE_ANON_KEY.');
    runApp(const _MisconfiguredApp());
    return;
  }

  await Supabase.initialize(
    url: Env.supabaseUrl,
    // Our key is a publishable (sb_publishable_...) key.
    publishableKey: Env.supabaseAnonKey,
  );
  log.i('SaldoCerto iniciado.');

  runApp(const ProviderScope(child: SaldoCertoApp()));
}

/// Shown when the app is launched without a valid `.env` file.
class _MisconfiguredApp extends StatelessWidget {
  const _MisconfiguredApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Builder(
              builder: (context) {
                final l10n = AppLocalizations.of(context);
                return Text(
                  '${l10n.configMissingTitle}\n\n${l10n.configMissingBody}',
                  textAlign: TextAlign.center,
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
