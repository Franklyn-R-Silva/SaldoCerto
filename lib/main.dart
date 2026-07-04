// Dart imports:
import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'app/app.dart';
import 'core/config/env.dart';
import 'core/logging/app_logger.dart';
import 'core/notifications/notification_service.dart';
import 'core/offline/local_store.dart';
import 'core/offline/sync_engine.dart';
import 'core/security/app_lock_provider.dart';
import 'l10n/app_localizations.dart';

/// True once Sentry has been initialized (a `SENTRY_DSN` was provided), so the
/// error handlers know whether crash reporting is available.
bool _sentryReady = false;

void main() {
  // Global error boundary: everything runs inside a guarded zone so no error
  // escapes unlogged. Framework build errors, async/platform errors and
  // uncaught zone errors are all routed through [log] (and Sentry if enabled).
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        log.e('Erro de UI não tratado',
            error: details.exception, stackTrace: details.stack);
        if (_sentryReady) {
          unawaited(Sentry.captureException(details.exception,
              stackTrace: details.stack));
        }
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        log.e('Erro assíncrono não tratado', error: error, stackTrace: stack);
        if (_sentryReady) {
          unawaited(Sentry.captureException(error, stackTrace: stack));
        }
        return true;
      };

      // Carrega o arquivo .env contendo SUPABASE_URL e SUPABASE_ANON_KEY.
      try {
        await dotenv.load(fileName: '.env');
      } catch (_) {
        log.w('Arquivo .env não encontrado.');
      }

      // Crash reporting (opt-in): só ativa quando um SENTRY_DSN é fornecido.
      if (Env.isSentryConfigured) {
        try {
          await SentryFlutter.init((options) {
            options.dsn = Env.sentryDsn;
            options.tracesSampleRate = 0.2;
            options.environment = kReleaseMode ? 'production' : 'debug';
          });
          _sentryReady = true;
        } catch (e) {
          log.w('Sentry indisponível: $e');
        }
      }

      // pt-BR date symbols for intl formatting.
      await initializeDateFormatting('pt_BR');

      // Local notifications (no-op on web).
      await NotificationService.instance.init();

      // AdMob (mobile only). Init is fire-and-forget; the banner loads later.
      if (!kIsWeb) {
        unawaited(MobileAds.instance.initialize());
      }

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

      // Offline persistence: a local SQLite mirror + mutation queue. Only on
      // mobile — web stays online-only (SQLite has no web backend). Failure to
      // open it is non-fatal: the app just runs online-only.
      LocalStore? localStore;
      if (!kIsWeb) {
        try {
          localStore = await LocalStore.open();
        } catch (e) {
          log.w('Cache offline indisponível: $e');
        }
      }

      // App lock: preload the persisted flag so the lock gate can lock on the
      // very first frame. Reading it async (as before) briefly left balances
      // visible without authentication on cold start.
      var appLockEnabled = false;
      try {
        final prefs = await SharedPreferences.getInstance();
        appLockEnabled = prefs.getBool(appLockPrefKey) ?? false;
      } catch (e) {
        log.w('Falha ao ler o bloqueio do app: $e');
      }

      runApp(ProviderScope(
        overrides: [
          if (localStore != null)
            localStoreProvider.overrideWithValue(localStore),
          appLockInitialProvider.overrideWithValue(appLockEnabled),
        ],
        child: const SaldoCertoApp(),
      ));
    },
    (error, stack) {
      log.e('Erro fatal não capturado', error: error, stackTrace: stack);
      if (_sentryReady) {
        unawaited(Sentry.captureException(error, stackTrace: stack));
      }
    },
  );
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
