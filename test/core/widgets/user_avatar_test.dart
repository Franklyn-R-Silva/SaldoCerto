// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/core/widgets/user_avatar.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/profile/domain/models/profile.dart';

Future<void> _pumpWithName(WidgetTester tester, String fullName) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        // No Supabase user → no photo and no email, so the widget always
        // renders the name-derived initials.
        currentUserProvider.overrideWithValue(null),
        profileProvider.overrideWith(
          (ref) async => Profile(id: 'u', fullName: fullName, monthlySalary: 0),
        ),
      ],
      child: const MaterialApp(home: Scaffold(body: UserAvatar())),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('uses the first and last initial of a full name', (tester) async {
    await _pumpWithName(tester, 'João Silva');
    expect(find.text('JS'), findsOneWidget);
  });

  testWidgets('uses the single initial of a one-word name', (tester) async {
    await _pumpWithName(tester, 'João');
    expect(find.text('J'), findsOneWidget);
  });

  // Regression: the name was split on trimmed whitespace but the single-word
  // fallback indexed the RAW string, so a leading space rendered a blank
  // avatar instead of the initial.
  testWidgets('ignores leading whitespace in a one-word name', (tester) async {
    await _pumpWithName(tester, '  João');
    expect(find.text('J'), findsOneWidget);
  });

  testWidgets('ignores surrounding whitespace in a full name', (tester) async {
    await _pumpWithName(tester, '  João Silva  ');
    expect(find.text('JS'), findsOneWidget);
  });

  // Regression: a whitespace-only name passed the isNotEmpty check and
  // rendered a space rather than the '?' placeholder.
  testWidgets('falls back to ? when the name is only whitespace', (tester) async {
    await _pumpWithName(tester, '   ');
    expect(find.text('?'), findsOneWidget);
  });
}
