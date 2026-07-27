// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/help/presentation/widgets/help_navigation.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('helpDestinationFor maps known ids and skips help/unknown', () async {
    final l10n = await AppLocalizations.delegate.load(const Locale('pt'));

    // Known screen ids resolve to a labeled destination.
    final reports = helpDestinationFor('reports', l10n);
    expect(reports, isNotNull);
    expect(reports!.label, contains('Relatórios'));

    expect(helpDestinationFor('insights', l10n), isNotNull);
    expect(helpDestinationFor('dashboard', l10n), isNotNull);
    expect(helpDestinationFor('assistant', l10n), isNotNull);

    // The Help screen itself: no button back to where the user already is.
    expect(helpDestinationFor('help', l10n), isNull);
    // Unknown / invalid id → null (defensive; the server allowlist should
    // already prevent this).
    expect(helpDestinationFor('bogus', l10n), isNull);
  });
}
