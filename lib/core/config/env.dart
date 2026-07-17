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
  static const String _defAdBanner = String.fromEnvironment('ADMOB_BANNER_ID');
  static const String _defLaunchOffer = String.fromEnvironment('LAUNCH_OFFER');
  static const String _defVerify = String.fromEnvironment('VERIFY_PURCHASES');
  static const String _defForcePlan = String.fromEnvironment('FORCE_PLAN');
  static const String _defPixKey = String.fromEnvironment('PIX_KEY');
  static const String _defPixName = String.fromEnvironment('PIX_MERCHANT_NAME');
  static const String _defPixCity = String.fromEnvironment('PIX_MERCHANT_CITY');
  static const String _defStripeLink =
      String.fromEnvironment('STRIPE_PAYMENT_LINK');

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

  /// Real AdMob banner ad unit id. Empty falls back to Google's test id in
  /// debug and shows no ad in release (see [AdConfig]).
  static String get adBannerUnitId => _read('ADMOB_BANNER_ID', _defAdBanner);

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  static bool get isGoogleConfigured => googleWebClientId.isNotEmpty;

  /// Highlights a launch offer on the plans page. Set `LAUNCH_OFFER=true` while
  /// running a promotional price in the Play Console. The price itself comes
  /// from the store; this only shows the "launch offer" badge.
  static bool get isLaunchOffer =>
      _read('LAUNCH_OFFER', _defLaunchOffer).toLowerCase() == 'true';

  /// When true, purchases are validated by the `verify-purchase` edge function
  /// (server writes `profiles.plan`), and the client stops writing the plan
  /// itself. Set after deploying the function. Default false = client-trusted
  /// (fine for MVP).
  static bool get verifyPurchases =>
      _read('VERIFY_PURCHASES', _defVerify).toLowerCase() == 'true';

  /// **Debug only** entitlement override: `--dart-define=FORCE_PLAN=free|no_ads|pro`
  /// (or `FORCE_PLAN` in `.env`). Lets you test the premium/Pro UI locally
  /// without Play Billing. Ignored entirely in release builds — see
  /// [PremiumController], which only reads this behind `kDebugMode`, so it can
  /// never grant entitlements in a published app.
  static String get forcePlan =>
      _read('FORCE_PLAN', _defForcePlan).toLowerCase();

  /// The Pix key that receives premium payments. A Pix key is a receiving
  /// address (not a secret), so it ships with a default; override in `.env`.
  static String get pixKey =>
      _read('PIX_KEY', _defPixKey.isNotEmpty
          ? _defPixKey
          : '00000000-0000-0000-0000-000000000000');

  /// Payer-visible recipient name (EMV field, ASCII, ≤25 chars).
  static String get pixMerchantName => _read('PIX_MERCHANT_NAME',
      _defPixName.isNotEmpty ? _defPixName : 'Franklyn Roberto da Silva');

  /// Payer-visible recipient city (EMV field, ASCII, ≤15 chars).
  static String get pixMerchantCity => _read('PIX_MERCHANT_CITY',
      _defPixCity.isNotEmpty ? _defPixCity : 'SAO PAULO');

  /// Optional Stripe Payment Link (0% store cut). Empty hides the Stripe button.
  static String get stripePaymentLink =>
      _read('STRIPE_PAYMENT_LINK', _defStripeLink);
}
