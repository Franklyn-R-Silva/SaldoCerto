// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:showcaseview/showcaseview.dart';

// Project imports:
import 'package:saldocerto/core/analytics/analytics_service.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// One spotlight step: the [key] must be attached to a [Showcase] in the screen
/// build (in the same [ScreenTutorialHost.tutorialScope]).
class TutorialStep {
  const TutorialStep({required this.key, required this.title, required this.description});

  final GlobalKey key;
  final String title;
  final String description;
}

/// Applies the app's shared Next / Previous / Skip tooltip actions to [view] so
/// every showcase-based tour (the shell walkthrough and each per-screen
/// spotlight) reads identically. [hidePrevOn]/[hideSkipOn] suppress a button on
/// specific steps (no "back" on the first, no "skip" on the last).
void configureTutorialActions(
  ShowcaseView view,
  AppLocalizations l10n,
  ColorScheme scheme, {
  List<GlobalKey> hidePrevOn = const [],
  List<GlobalKey> hideSkipOn = const [],
}) {
  view
    ..globalTooltipActionConfig = const TooltipActionConfig(
      position: TooltipActionPosition.inside,
      alignment: MainAxisAlignment.spaceBetween,
      actionGap: 12,
    )
    ..globalTooltipActions = [
      TooltipActionButton(
        type: TooltipDefaultActionType.previous,
        name: l10n.tutorialPrevious,
        backgroundColor: Colors.transparent,
        textStyle: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
        hideActionWidgetForShowcase: hidePrevOn,
      ),
      TooltipActionButton(
        type: TooltipDefaultActionType.skip,
        name: l10n.tutorialSkip,
        backgroundColor: Colors.transparent,
        textStyle: TextStyle(color: scheme.onSurfaceVariant, fontWeight: FontWeight.w600),
        hideActionWidgetForShowcase: hideSkipOn,
      ),
      TooltipActionButton(
        type: TooltipDefaultActionType.next,
        name: l10n.tutorialNext,
        backgroundColor: scheme.primary,
        textStyle: TextStyle(color: scheme.onPrimary, fontWeight: FontWeight.w700),
      ),
    ];
}

/// Wraps a [target] in a [Showcase] configured for a [TutorialStep], using this
/// screen's [scope] so its spotlight never clashes with the shell walkthrough.
Widget tutorialTarget(TutorialStep step, String scope, Widget target) {
  return Showcase(key: step.key, scope: scope, title: step.title, description: step.description, child: target);
}

/// Drop-in behavior for a screen that owns a one-time spotlight tour.
///
/// A screen mixes this into its [ConsumerState], provides a [tourId] +
/// [tutorialScope] + [tutorialSteps], wraps its target widgets with
/// [tutorialTarget], and calls [maybeStartTutorial] from `build`. The tour then
/// auto-plays once on the first eligible visit (armed new user, not yet seen)
/// and is marked seen up-front so it never repeats — even on force-close.
mixin ScreenTutorialHost<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  /// Stable id in [TourIds] / `profiles.tutorials_seen`.
  String get tourId;

  /// Unique showcase scope for this screen (keeps it isolated from the shell).
  String get tutorialScope;

  /// Ordered steps; each [TutorialStep.key] must be attached via [tutorialTarget].
  List<TutorialStep> tutorialSteps(AppLocalizations l10n);

  bool _tutorialHandled = false;

  @override
  void initState() {
    super.initState();
    ShowcaseView.register(
      scope: tutorialScope,
      autoPlay: false,
      enableAutoScroll: true,
      onFinish: () {
        unawaited(ref.read(analyticsProvider).tutorialCompleted(tourId));
        unawaited(_markSeen());
      },
      onDismiss: (_) {
        unawaited(ref.read(analyticsProvider).tutorialDismissed(tourId, 0));
        unawaited(_markSeen());
      },
    );
  }

  @override
  void dispose() {
    ShowcaseView.getNamed(tutorialScope).unregister();
    super.dispose();
  }

  /// Call from `build`. Schedules the tour on the first eligible visit.
  void maybeStartTutorial() {
    if (_tutorialHandled) return;
    final tut = ref.watch(tutorialControllerProvider);
    final walkthroughActive = ref.watch(tutorialActiveProvider);
    if (!tut.shouldAutoShow(tourId) || walkthroughActive) return;
    _tutorialHandled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) startTutorial();
    });
  }

  /// Starts (or replays) the spotlight now.
  void startTutorial() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final steps = tutorialSteps(l10n);
    if (steps.isEmpty) return;
    // Record it up-front so a force-close mid-tour can't make it re-appear.
    unawaited(ref.read(tutorialControllerProvider.notifier).markSeen(tourId));
    final view = ShowcaseView.getNamed(tutorialScope);
    configureTutorialActions(view, l10n, scheme, hidePrevOn: [steps.first.key], hideSkipOn: [steps.last.key]);
    view.startShowCase(steps.map((s) => s.key).toList());
  }

  Future<void> _markSeen() => ref.read(tutorialControllerProvider.notifier).markSeen(tourId);
}
