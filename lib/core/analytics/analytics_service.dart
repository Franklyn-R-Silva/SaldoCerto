// Package imports:
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../logging/app_logger.dart';

/// Thin wrapper over Firebase Analytics for product telemetry — currently the
/// onboarding tutorial funnel (which steps users reach, complete or skip), so
/// the tour can be improved from real drop-off data instead of guesses.
///
/// No-ops when Analytics is unavailable (the [FirebaseAnalytics] is null): web
/// builds, tests, and any run where Firebase wasn't initialized (no
/// google-services.json). Failures are swallowed (logged) — telemetry must
/// never break a user flow.
class AnalyticsService {
  const AnalyticsService(this._analytics);

  final FirebaseAnalytics? _analytics;

  Future<void> _log(String name, [Map<String, Object>? params]) async {
    final analytics = _analytics;
    if (analytics == null) return;
    try {
      await analytics.logEvent(name: name, parameters: params);
    } catch (e) {
      log.w('Analytics falhou ($name): $e');
    }
  }

  /// A tutorial step became visible ([step] is 0-based within [tour]).
  Future<void> tutorialStep(String tour, int step) =>
      _log('tutorial_step', {'tour': tour, 'step': step});

  /// The user finished [tour] to the end.
  Future<void> tutorialCompleted(String tour) =>
      _log('tutorial_complete', {'tour': tour});

  /// The user skipped/closed [tour] at [step] (0-based) before finishing.
  Future<void> tutorialDismissed(String tour, int step) =>
      _log('tutorial_dismiss', {'tour': tour, 'step': step});

  /// A page-tutorial sheet was shown for [tour].
  Future<void> tutorialPageViewed(String tour) =>
      _log('tutorial_page_view', {'tour': tour});
}

/// The app-wide analytics wrapper. Overridden in `main()` with the real Firebase
/// instance when available; otherwise a no-op (web/tests/unconfigured Firebase).
final analyticsProvider =
    Provider<AnalyticsService>((ref) => const AnalyticsService(null));
