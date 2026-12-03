// Dart imports:
import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter/material.dart';

// Package imports:
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/app/app.dart';
import 'package:saldocerto/core/analytics/analytics_service.dart';
import 'package:saldocerto/core/config/env.dart';
import 'package:saldocerto/core/config/feature_flags.dart';
import 'package:saldocerto/core/logging/app_logger.dart';
import 'package:saldocerto/core/notifications/notification_service.dart';
import 'package:saldocerto/core/offline/local_store.dart';
import 'package:saldocerto/core/offline/sync_engine.dart';
import 'package:saldocerto/core/security/app_lock_provider.dart';
import 'package:saldocerto/core/support/bug_report.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// True once Firebase is initialized (google-services.json present), so the
/// error handlers know whether Crashlytics reporting is available.
bool _crashlyticsReady = false;

void main() {
  // Global error boundary: everything runs inside a guarded zone so no error
  // escapes unlogged. Framework build errors, async/platform errors and
  // uncaught zone errors are all routed through [log] (and Crashlytics if
  // configured).
  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Friendly fallback for widget build errors in release (instead of the red
      // screen). Debug keeps Flutter's detailed error to aid development.
      if (kReleaseMode) {
        ErrorWidget.builder = (details) => const _CrashFallback();
      }

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        log.e('Erro de UI não tratado', error: details.exception, stackTrace: details.stack);
        if (_crashlyticsReady) {
          unawaited(FirebaseCrashlytics.instance.recordFlutterError(details));
        }
      };
      PlatformDispatcher.instance.onError = (error, stack) {
        log.e('Erro assíncrono não tratado', error: error, stackTrace: stack);
        unawaited(saveLastCrash(error, stack));
        if (_crashlyticsReady) {
          unawaited(FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
        }
        return true;
      };

      // Carrega o arquivo .env contendo SUPABASE_URL e SUPABASE_ANON_KEY.
      try {
        await dotenv.load(fileName: '.env');
      } catch (_) {
        log.w('Arquivo .env não encontrado.');
      }

      // Crash reporting (Firebase Crashlytics) — só ativa quando o Firebase está
      // configurado (google-services.json presente). Sem ele, o app apenas
      // registra localmente (não é fatal).
      if (!kIsWeb) {
        try {
          await Firebase.initializeApp();
          _crashlyticsReady = true;
        } catch (e) {
          log.w('Crashlytics indisponível (Firebase não configurado): $e');
        }
      }

      // pt-BR date symbols for intl formatting.
      await initializeDateFormatting('pt_BR');

      // Local notifications (no-op on web).
      await NotificationService.instance.init();

      // AdMob (mobile only, and only while ads are on: the SDK reads the
      // advertising ID even if no banner is ever shown). Fire-and-forget.
      if (kAdsEnabled && !kIsWeb) {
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

      // Product analytics (tutorial funnel). Only when Firebase initialized
      // (mobile, google-services.json present); a no-op otherwise, so web and
      // unconfigured builds send nothing.
      AnalyticsService? analytics;
      if (_crashlyticsReady) {
        try {
          analytics = AnalyticsService(FirebaseAnalytics.instance);
        } catch (e) {
          log.w('Analytics indisponível: $e');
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

      runApp(
        ProviderScope(
          overrides: [
            if (localStore != null) localStoreProvider.overrideWithValue(localStore),
            if (analytics != null) analyticsProvider.overrideWithValue(analytics),
            appLockInitialProvider.overrideWithValue(appLockEnabled),
          ],
          child: const SaldoCertoApp(),
        ),
      );
    },
    (error, stack) {
      log.e('Erro fatal não capturado', error: error, stackTrace: stack);
      unawaited(saveLastCrash(error, stack));
      if (_crashlyticsReady) {
        unawaited(FirebaseCrashlytics.instance.recordError(error, stack, fatal: true));
      }
    },
  );
}

/// Minimal, dependency-free fallback rendered when a widget fails to build in
/// release (replaces Flutter's red error screen). Kept plain (no Material) since
/// it may render around the app root, before any MaterialApp exists.
class _CrashFallback extends StatelessWidget {
  const _CrashFallback();

  @override
  Widget build(BuildContext context) {
    return const Directionality(
      textDirection: TextDirection.ltr,
      child: ColoredBox(
        color: Color(0xFF10141A),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'Ops, algo deu errado aqui.\nVolte e tente novamente.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Color(0xB3FFFFFF), fontSize: 15),
            ),
          ),
        ),
      ),
    );
  }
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
                return Text('${l10n.configMissingTitle}\n\n${l10n.configMissingBody}', textAlign: TextAlign.center);
              },
            ),
          ),
        ),
      ),
    );
  }
}
