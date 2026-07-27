// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/analytics/analytics_service.dart';
import 'package:saldocerto/core/widgets/app_bottom_sheet.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// Content of a single per-page tutorial sheet: a hero icon, a title, and a
/// short list of tips about that page.
class PageTutorialContent {
  const PageTutorialContent({required this.icon, required this.title, required this.points});

  final IconData icon;
  final String title;
  final List<String> points;
}

/// The tutorial content for a per-page tour [id], or `null` for ids without a
/// page tutorial (e.g. [TourIds.shell], which is the interactive walkthrough).
/// Central registry so pages and the Help screen stay in sync.
PageTutorialContent? tutorialContentFor(String id, AppLocalizations l10n) {
  switch (id) {
    case TourIds.transactions:
      return PageTutorialContent(
        icon: Icons.receipt_long_rounded,
        title: l10n.tutorialPageTransactionsTitle,
        points: [l10n.tutorialPageTransactionsP1, l10n.tutorialPageTransactionsP2],
      );
    case TourIds.budget:
      return PageTutorialContent(
        icon: Icons.pie_chart_rounded,
        title: l10n.tutorialPageBudgetTitle,
        points: [l10n.tutorialPageBudgetP1, l10n.tutorialPageBudgetP2],
      );
    case TourIds.bills:
      return PageTutorialContent(
        icon: Icons.event_repeat_rounded,
        title: l10n.tutorialPageBillsTitle,
        points: [l10n.tutorialPageBillsP1, l10n.tutorialPageBillsP2],
      );
    case TourIds.reports:
      return PageTutorialContent(
        icon: Icons.bar_chart_rounded,
        title: l10n.tutorialPageReportsTitle,
        points: [l10n.tutorialPageReportsP1, l10n.tutorialPageReportsP2],
      );
    case TourIds.goals:
      return PageTutorialContent(
        icon: Icons.savings_rounded,
        title: l10n.tutorialPageGoalsTitle,
        points: [l10n.tutorialPageGoalsP1, l10n.tutorialPageGoalsP2],
      );
    case TourIds.wallets:
      return PageTutorialContent(
        icon: Icons.account_balance_wallet_rounded,
        title: l10n.tutorialPageWalletsTitle,
        points: [l10n.tutorialPageWalletsP1, l10n.tutorialPageWalletsP2],
      );
    case TourIds.calendar:
      return PageTutorialContent(
        icon: Icons.calendar_month_rounded,
        title: l10n.tutorialPageCalendarTitle,
        points: [l10n.tutorialCalendarMonthDesc, l10n.tutorialCalendarLegendDesc, l10n.tutorialCalendarDayDesc],
      );
    case TourIds.insights:
      return PageTutorialContent(
        icon: Icons.auto_awesome_rounded,
        title: l10n.tutorialPageInsightsTitle,
        points: [l10n.tutorialInsightsBannerDesc, l10n.tutorialInsightsCardDesc, l10n.tutorialInsightsMonthDesc],
      );
    case TourIds.search:
      return PageTutorialContent(
        icon: Icons.search_rounded,
        title: l10n.tutorialPageSearchTitle,
        points: [l10n.tutorialSearchFieldDesc, l10n.tutorialSearchTypeDesc, l10n.tutorialSearchFiltersDesc],
      );
    case TourIds.profile:
      return PageTutorialContent(
        icon: Icons.person_rounded,
        title: l10n.tutorialPageProfileTitle,
        points: [l10n.tutorialPageProfileP1, l10n.tutorialPageProfileP2, l10n.tutorialPageProfileP3],
      );
    default:
      return null;
  }
}

/// Wraps a page body and shows its one-time tutorial the first time a *new*
/// user opens it.
///
/// It auto-fires only when: the flags are loaded, the user is new, this tour
/// has not been seen, the shell welcome walkthrough is already done, and that
/// walkthrough is not currently on screen. The tour is marked seen up-front, so
/// it never re-appears — including after closing and reopening the app.
class PageTutorial extends ConsumerStatefulWidget {
  const PageTutorial({required this.id, required this.contentBuilder, required this.child, super.key});

  final String id;
  final PageTutorialContent Function(AppLocalizations l10n) contentBuilder;
  final Widget child;

  @override
  ConsumerState<PageTutorial> createState() => _PageTutorialState();
}

class _PageTutorialState extends ConsumerState<PageTutorial> {
  bool _handled = false;

  @override
  Widget build(BuildContext context) {
    final tut = ref.watch(tutorialControllerProvider);
    final walkthroughActive = ref.watch(tutorialActiveProvider);

    final eligible = tut.shouldAutoShow(widget.id) && tut.seen.contains(TourIds.shell) && !walkthroughActive;

    if (!_handled && eligible) {
      _handled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_show()));
    }

    return widget.child;
  }

  Future<void> _show() async {
    if (!mounted) return;
    // Record it before showing so a force-close can never make it re-appear.
    await ref.read(tutorialControllerProvider.notifier).markSeen(widget.id);
    if (!mounted) return;
    unawaited(ref.read(analyticsProvider).tutorialPageViewed(widget.id));
    await showPageTutorialSheet(context, widget.contentBuilder(AppLocalizations.of(context)));
  }
}

/// Shows a page tutorial as a modal bottom sheet. Also used by the Help screen
/// to preview a page tutorial on demand.
Future<void> showPageTutorialSheet(BuildContext context, PageTutorialContent content) {
  return showAppSheet<void>(
    context,
    builder: (ctx) {
      final l10n = AppLocalizations.of(ctx);
      final theme = Theme.of(ctx);
      final scheme = theme.colorScheme;
      final viewInsets = MediaQuery.of(ctx).viewInsets;

      return SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.lg + viewInsets.bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [scheme.primary, scheme.primary.withValues(alpha: 0.7)],
                    ),
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    boxShadow: [
                      BoxShadow(
                        color: scheme.primary.withValues(alpha: 0.3),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Icon(content.icon, color: scheme.onPrimary, size: 32),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                content.title,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: AppSpacing.lg),
              ...content.points.map((p) => _TutorialBullet(text: p)),
              const SizedBox(height: AppSpacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
                ),
                child: Text(l10n.tutorialGotIt),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _TutorialBullet extends StatelessWidget {
  const _TutorialBullet({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.check_circle_rounded, size: 20, color: scheme.primary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium?.copyWith(height: 1.4))),
        ],
      ),
    );
  }
}
