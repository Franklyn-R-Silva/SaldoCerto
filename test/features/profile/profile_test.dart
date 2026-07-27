// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/profile/domain/models/profile.dart';

void main() {
  group('Profile.fromMap tutorial fields', () {
    test('parses tutorials_seen and tutorials_armed', () {
      final p = Profile.fromMap({
        'id': 'u1',
        'monthly_salary': 1000,
        'tutorials_seen': ['shell', 'budget'],
        'tutorials_armed': true,
      });
      expect(p.tutorialsSeen, ['shell', 'budget']);
      expect(p.tutorialsArmed, isTrue);
    });

    test('defaults to empty/false when the columns are absent', () {
      final p = Profile.fromMap({'id': 'u1', 'monthly_salary': 0});
      expect(p.tutorialsSeen, isEmpty);
      expect(p.tutorialsArmed, isFalse);
    });

    test('reads plan and defaults to free', () {
      expect(
        Profile.fromMap({'id': 'u1', 'monthly_salary': 0, 'plan': 'pro'}).plan,
        'pro',
      );
      expect(
        Profile.fromMap({'id': 'u1', 'monthly_salary': 0}).plan,
        'free',
      );
    });

    test('copyWith preserves tutorial fields', () {
      final p = Profile.fromMap({
        'id': 'u1',
        'monthly_salary': 0,
        'tutorials_seen': ['shell'],
        'tutorials_armed': true,
      }).copyWith(monthlySalary: 500);
      expect(p.tutorialsSeen, ['shell']);
      expect(p.tutorialsArmed, isTrue);
    });
  });
}
