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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load .env if present. It's optional: values can also come from
  // --dart-define-from-file, so a missing file is not fatal.
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {
    log.w('.env não encontrado — usando --dart-define (se houver).');
  }

  // pt-BR date symbols for intl formatting.
  await initializeDateFormatting('pt_BR');

  // Local notifications (no-op on web).
  await NotificationService.instance.init();

  if (!Env.isConfigured) {
    log.e('Configuração ausente: SUPABASE_URL / SUPABASE_ANON_KEY.');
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

/// Shown when the app is launched without `--dart-define-from-file=env.json`.
class _MisconfiguredApp extends StatelessWidget {
  const _MisconfiguredApp();

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Configuração ausente.\n\n'
              'Rode com:\n'
              'flutter run --dart-define-from-file=env.json',
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );
  }
}
