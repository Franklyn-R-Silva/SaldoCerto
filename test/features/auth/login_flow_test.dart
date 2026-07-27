// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/app/app.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/auth/data/auth_repository.dart';
import 'package:saldocerto/features/auth/presentation/screens/login_screen.dart';

class _MockClient extends Mock implements SupabaseClient {}

class _MockAuth extends Mock implements GoTrueClient {}

class _MockAuthRepo extends Mock implements AuthRepository {}

/// End-to-end-ish coverage of the login flow, mounting the whole app tree
/// (`MaterialApp.router` + go_router + LockGate + themes/i18n) headless — the
/// same approach as `integration_test/app_boot_test.dart`, but as a widget test
/// so it runs under `flutter test` (no device) and stays deterministic: the
/// Supabase client is mocked (logged out) and the auth repository is faked, so
/// there is no network. Covers the logged-out → login redirect, client-side
/// validation gating, and the form → controller → repository wiring.
void main() {
  late _MockAuth auth;
  late _MockClient client;
  late _MockAuthRepo repo;

  setUp(() {
    auth = _MockAuth();
    when(() => auth.currentUser).thenReturn(null);
    when(() => auth.onAuthStateChange)
        .thenAnswer((_) => const Stream<AuthState>.empty());
    client = _MockClient();
    when(() => client.auth).thenReturn(auth);
    repo = _MockAuthRepo();
  });

  Future<void> pumpLogin(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          supabaseClientProvider.overrideWithValue(client),
          authRepositoryProvider.overrideWithValue(repo),
        ],
        child: const SaldoCertoApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('logged out lands on the login screen', (tester) async {
    await pumpLogin(tester);
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('client-side validation blocks sign-in with empty fields',
      (tester) async {
    await pumpLogin(tester);

    await tester.tap(find.byType(FilledButton)); // "Entrar"
    await tester.pumpAndSettle();

    // Empty email + password fail validation, so the repository is never called
    // and the user stays on the login screen.
    verifyNever(() => repo.signInWithEmail(
        email: any(named: 'email'), password: any(named: 'password')));
    expect(find.byType(LoginScreen), findsOneWidget);
  });

  testWidgets('valid credentials drive signInWithEmail with the typed values',
      (tester) async {
    when(() => repo.signInWithEmail(
            email: any(named: 'email'), password: any(named: 'password')))
        .thenThrow(const AuthException('Invalid login credentials'));

    await pumpLogin(tester);

    // Two TextFormFields: [0] e-mail, [1] password (PasswordField wraps one).
    await tester.enterText(
        find.byType(TextFormField).at(0), 'teste@exemplo.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'senha123');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    // Validation passes → the exact typed credentials reach the repository.
    verify(() => repo.signInWithEmail(
        email: 'teste@exemplo.com', password: 'senha123')).called(1);
    // Sign-in failed (thrown), so the redirect keeps us on the login screen.
    expect(find.byType(LoginScreen), findsOneWidget);
  });
}
