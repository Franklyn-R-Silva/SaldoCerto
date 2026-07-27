// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/home/presentation/widgets/page_tutorial.dart';
import 'package:saldocerto/l10n/app_localizations_pt.dart';

/// Guards against a latent crash: `MainShell._pageFor` and the Help screen call
/// `tutorialContentFor(id, l10n)!` (non-null assertion). A future TourId typo /
/// a page added without registering its content would return null and crash at
/// runtime. This pins the mapping so that regression fails a test, not the app.
void main() {
  final l10n = AppLocalizationsPt();

  /// Every per-page tour that must have tutorial content registered.
  const withContent = [
    TourIds.transactions,
    TourIds.budget,
    TourIds.bills,
    TourIds.reports,
    TourIds.goals,
    TourIds.wallets,
    TourIds.calendar,
    TourIds.insights,
    TourIds.search,
    TourIds.profile,
  ];

  for (final id in withContent) {
    test('tutorialContentFor("$id") is registered with non-empty content', () {
      final content = tutorialContentFor(id, l10n);
      expect(content, isNotNull, reason: 'missing page tutorial for "$id"');
      expect(content!.title, isNotEmpty);
      expect(content.points, isNotEmpty);
    });
  }

  test('the interactive shell walkthrough has no page-sheet content', () {
    // TourIds.shell is the showcase walkthrough, not a bottom-sheet page tour.
    expect(tutorialContentFor(TourIds.shell, l10n), isNull);
  });
}
