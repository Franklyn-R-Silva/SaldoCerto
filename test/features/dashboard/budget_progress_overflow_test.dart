// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';
import 'package:saldocerto/features/dashboard/presentation/widgets/budget_progress_section.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// A narrow phone (360dp), optionally at a large accessibility font scale.
///
/// Note these are deliberately harsh: widget tests render with the test font,
/// where every glyph is a full em square, so text measures much wider here than
/// in real Roboto. That makes this a worst-case proxy which also stands in for
/// longer translations (the app ships pt/en/es). The bar is that these rows must
/// not overflow for ANY font metrics or text scale — not that a specific phone
/// overflows by a specific number of pixels.
Future<void> _pumpAt(WidgetTester tester, {required double textScale, required double width}) {
  tester.view.physicalSize = Size(width, 1200);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.reset);

  const category = Category(
    id: 'c1',
    // A long, realistic pt-BR category name.
    name: 'Alimentação e supermercado',
    colorValue: 0xFF2196F3,
    iconKey: 'restaurant',
    // A large limit so the formatted money string is at its longest.
    monthlyLimit: 1234567.89,
  );

  return tester.pumpWidget(
    ProviderScope(
      overrides: [
        categorySpendProvider.overrideWithValue(const [
          CategorySpend(category: category, spent: 1111111.11),
        ]),
        // Privacy mode reads the signed-in id off the Supabase client; keep the
        // widget off Supabase and render the real (unmasked) amounts, which are
        // the widest case anyway.
        authUserIdProvider.overrideWithValue(null),
      ],
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('pt'),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child ?? const SizedBox.shrink(),
        ),
        home: const Scaffold(
          body: SingleChildScrollView(child: BudgetProgressSection()),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('budget rows do not overflow at the default text scale', (tester) async {
    await _pumpAt(tester, textScale: 1.0, width: 360);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('budget rows do not overflow at a large accessibility text scale', (tester) async {
    await _pumpAt(tester, textScale: 2.0, width: 360);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('budget rows do not overflow on a small screen at a large text scale', (tester) async {
    await _pumpAt(tester, textScale: 2.0, width: 320);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
