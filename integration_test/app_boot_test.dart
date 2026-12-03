// App boot E2E (real end-to-end, not an isolated widget): mounts the whole
// SaldoCerto tree (MaterialApp.router, go_router, LockGate, themes, i18n)
// and checks the signed-out user's path to the login screen.
//
// Deterministic and backend-free: the SupabaseClient is mocked (null session), so
// the test runs headless via `flutter test integration_test/` in CI, with no
// emulator or network. Flows that need a real session run on a device against
// a test Supabase project; see integration_test/README.md.

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/app/app.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/auth/presentation/screens/login_screen.dart';

class _MockSupabaseClient extends Mock implements SupabaseClient {}

class _MockGoTrueClient extends Mock implements GoTrueClient {}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('signed-out boot renders the login screen', (tester) async {
    // Null session + empty auth stream → the router redirects to /login.
    final auth = _MockGoTrueClient();
    when(() => auth.currentUser).thenReturn(null);
    when(() => auth.onAuthStateChange)
        .thenAnswer((_) => const Stream<AuthState>.empty());
    final client = _MockSupabaseClient();
    when(() => client.auth).thenReturn(auth);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [supabaseClientProvider.overrideWithValue(client)],
        child: const SaldoCertoApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Reached the login screen with the essential fields visible.
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets); // e-mail
    expect(find.byType(FilledButton), findsOneWidget); // sign-in button
  });
}
