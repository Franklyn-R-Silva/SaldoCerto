// Package imports:
import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Runtime environment.
///
/// Values are read from a bundled `.env` file (via flutter_dotenv).
///
/// Never hardcode secrets here, and only ever the *publishable* Supabase key.
class Env {
  const Env._();

  static const String _defUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _defAnon = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _defGoogle =
      String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const String _defSentry = String.fromEnvironment('SENTRY_DSN');
  static const String _defAdBanner = String.fromEnvironment('ADMOB_BANNER_ID');

  static String _read(String key, String compileTimeDefault) {
    final fromDotenv = dotenv.isInitialized ? dotenv.maybeGet(key) : null;
    if (fromDotenv != null && fromDotenv.isNotEmpty) return fromDotenv;
    return compileTimeDefault;
  }

  static String get supabaseUrl => _read('SUPABASE_URL', _defUrl);

  /// The *publishable* (anon) key only. Never the service/secret key.
  static String get supabaseAnonKey => _read('SUPABASE_ANON_KEY', _defAnon);

  static String get googleWebClientId =>
      _read('GOOGLE_WEB_CLIENT_ID', _defGoogle);

  /// Sentry DSN for crash reporting. Optional: when empty, error reporting is
  /// disabled and the app logs locally only.
  static String get sentryDsn => _read('SENTRY_DSN', _defSentry);

  /// Real AdMob banner ad unit id. Empty falls back to Google's test id in
  /// debug and shows no ad in release (see [AdConfig]).
  static String get adBannerUnitId => _read('ADMOB_BANNER_ID', _defAdBanner);

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get isGoogleConfigured => googleWebClientId.isNotEmpty;

  static bool get isSentryConfigured => sentryDsn.isNotEmpty;
}
