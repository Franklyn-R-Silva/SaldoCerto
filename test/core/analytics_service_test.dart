// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/analytics/analytics_service.dart';

void main() {
  test('no-ops safely when Firebase Analytics is unavailable (null)', () async {
    // The default/unconfigured wrapper (web, tests, no google-services.json).
    // Telemetry must never throw into a user flow.
    const service = AnalyticsService(null);
    await service.tutorialStep('shell', 0);
    await service.tutorialCompleted('shell');
    await service.tutorialDismissed('shell', 3);
    await service.tutorialPageViewed('goals');
  });
}
