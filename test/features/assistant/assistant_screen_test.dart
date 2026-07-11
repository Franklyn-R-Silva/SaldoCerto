// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:saldocerto/l10n/app_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/assistant/data/assistant_repository.dart';
import 'package:saldocerto/features/assistant/domain/chat_message.dart';
import 'package:saldocerto/features/assistant/presentation/assistant_screen.dart';

class _MockRepo extends Mock implements AssistantRepository {}

Future<void> _pump(WidgetTester tester, AssistantRepository repo) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        authUserIdProvider.overrideWithValue('user-1'),
        assistantRepositoryProvider.overrideWithValue(repo),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: AssistantScreen(),
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('empty state offers example questions', (tester) async {
    await _pump(tester, _MockRepo());
    await tester.pumpAndSettle();
    // One of the example chips is visible before any conversation.
    expect(find.text('Qual é o meu saldo?'), findsOneWidget);
  });

  testWidgets('sending renders the question then the reply', (tester) async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'Seu saldo é R\$ 100,00.'));

    await _pump(tester, repo);
    await tester.enterText(find.byType(TextField), 'quanto tenho?');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('quanto tenho?'), findsOneWidget); // user bubble
    expect(find.text('Seu saldo é R\$ 100,00.'), findsOneWidget); // reply
  });

  testWidgets('a failure shows the localized error message', (tester) async {
    final repo = _MockRepo();
    when(() => repo.ask(any())).thenThrow(Exception('down'));

    await _pump(tester, repo);
    await tester.enterText(find.byType(TextField), 'e agora?');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pumpAndSettle();

    expect(find.text('Não consegui responder agora. Tente novamente.'),
        findsOneWidget);
  });
}
