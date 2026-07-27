// E2E de boot do app (end-to-end real, não widget isolado): monta a árvore
// inteira do SaldoCerto — MaterialApp.router, go_router, LockGate, temas, i18n —
// e verifica o caminho do usuário deslogado até a tela de login.
//
// Determinístico e sem backend: o SupabaseClient é mockado (sessão nula), então
// o teste roda headless via `flutter test integration_test/` no CI, sem
// emulador nem rede. Fluxos que exigem sessão real rodam num dispositivo contra
// um projeto Supabase de teste — ver integration_test/README.md.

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

  testWidgets('boot deslogado renderiza a tela de login', (tester) async {
    // Sessão nula + fluxo de auth vazio → o router redireciona para /login.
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

    // Chegou na tela de login com os campos essenciais visíveis.
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(TextFormField), findsWidgets); // e-mail
    expect(find.byType(FilledButton), findsOneWidget); // botão Entrar
  });
}
