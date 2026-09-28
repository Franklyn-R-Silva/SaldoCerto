// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/core/version/app_version.dart';
import 'package:saldocerto/core/widgets/app_drawer.dart';
import 'package:saldocerto/features/insights/application/insights_controller.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/profile/domain/models/profile.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

Future<void> _pump(WidgetTester tester) {
  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        // Keep the drawer off Supabase: fake the identity, profile, version and
        // insights it reads. Empty insights → no badge.
        currentUserProvider.overrideWithValue(null),
        profileProvider.overrideWith(
            (ref) async => const Profile(id: 'u', fullName: 'Teste', monthlySalary: 0)),
        appVersionProvider.overrideWith((ref) async => '1.0.0'),
        insightsControllerProvider.overrideWithValue(const <InsightCardData>[]),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('pt'),
        home: Scaffold(body: AppDrawer()),
      ),
    ),
  );
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('expanded drawer shows sections, a link and the search field',
      (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();

    expect(find.text('Perfil'), findsOneWidget);
    expect(find.text('Relatórios'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('search filters to matching destinations', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'metas');
    await tester.pumpAndSettle();

    expect(find.text('Metas de economia'), findsOneWidget);
    expect(find.text('Perfil'), findsNothing);
  });

  testWidgets('the calculators are listed under Ferramentas', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'calcul');
    await tester.pumpAndSettle();

    expect(find.text('Calculadoras'), findsOneWidget);
  });

  testWidgets('tapping a group reveals its children', (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();

    // Collapsed group: children hidden until tapped.
    expect(find.text('Visão geral'), findsNothing);
    await tester.tap(find.text('Relatórios'));
    await tester.pumpAndSettle();
    expect(find.text('Visão geral'), findsOneWidget);
  });

  testWidgets('collapsing to the rail hides labels and the search field',
      (tester) async {
    await _pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Perfil'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.chevron_left_rounded));
    await tester.pumpAndSettle();

    // Rail shows icons only — no text labels, no search field.
    expect(find.text('Perfil'), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });
}
