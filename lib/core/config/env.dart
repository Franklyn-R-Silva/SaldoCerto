/// Runtime environment, supplied via `--dart-define-from-file=env.json`.
///
/// Never hardcode secrets here. The values below are read from compile-time
/// defines so nothing sensitive lands in source control. See `env.example.json`.
class Env {
  const Env._();

  static const String supabaseUrl =
      String.fromEnvironment('SUPABASE_URL', defaultValue: '');

  /// The *publishable* (anon) key only. Never the service/secret key.
  static const String supabaseAnonKey =
      String.fromEnvironment('SUPABASE_ANON_KEY', defaultValue: '');

  static const String googleWebClientId =
      String.fromEnvironment('GOOGLE_WEB_CLIENT_ID', defaultValue: '');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get isGoogleConfigured => googleWebClientId.isNotEmpty;
}
