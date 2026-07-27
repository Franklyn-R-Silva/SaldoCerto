// Dart imports:
import 'dart:io' show Platform;

// Flutter imports:
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;

// Project imports:
import 'package:saldocerto/core/config/env.dart';

/// AdMob ad unit ids.
///
/// A real id (from `ADMOB_BANNER_ID` in `.env`) is always preferred. When none
/// is set we use **Google's official test id in debug** and **show no ad in
/// release** — never ship test ads to production. The AdMob *application* id
/// lives in `AndroidManifest.xml` and must likewise be swapped for the real one.
class AdConfig {
  const AdConfig._();

  // Google's official TEST banner ids (safe placeholders).
  static const _testBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const _testBannerIos = 'ca-app-pub-3940256099942544/2934735716';

  /// The banner ad unit id, or empty when ads should not load (web, or release
  /// without a real id configured).
  static String get bannerUnitId {
    final configured = Env.adBannerUnitId;
    if (configured.isNotEmpty) return configured;
    if (kIsWeb || !kDebugMode) return '';
    return Platform.isIOS ? _testBannerIos : _testBannerAndroid;
  }
}
