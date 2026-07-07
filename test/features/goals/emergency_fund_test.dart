// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/goals/presentation/emergency_fund_provider.dart';

void main() {
  group('EmergencyStatus', () {
    test('monthsSaved = saved / avg; recommended = 6× avg; progress clamps', () {
      const s = EmergencyStatus(saved: 6000, avgMonthly: 2000);
      expect(s.monthsSaved, 3);
      expect(s.recommended, 12000);
      expect(s.progress, closeTo(0.5, 1e-9));
    });

    test('saved above 6 months → progress clamps to 1', () {
      const s = EmergencyStatus(saved: 20000, avgMonthly: 2000);
      expect(s.monthsSaved, 10);
      expect(s.progress, 1.0);
    });

    test('avg 0 → no division by zero', () {
      const s = EmergencyStatus(saved: 5000, avgMonthly: 0);
      expect(s.monthsSaved, 0);
      expect(s.recommended, 0);
      expect(s.progress, 0);
    });
  });
}
