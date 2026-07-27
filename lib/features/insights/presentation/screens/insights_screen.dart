// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/widgets/animations/animated_press_card.dart';
import 'package:saldocerto/core/widgets/animations/staggered_item.dart';
import 'package:saldocerto/core/widgets/info_hint.dart';
import 'package:saldocerto/core/widgets/list_skeleton.dart';
import 'package:saldocerto/core/widgets/month_switcher.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/home/presentation/widgets/screen_tutorial.dart';
import 'package:saldocerto/features/insights/application/insights_controller.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

class InsightsScreen extends ConsumerStatefulWidget {
  const InsightsScreen({super.key});

  @override
  ConsumerState<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends ConsumerState<InsightsScreen> with ScreenTutorialHost<InsightsScreen> {
  final _kBanner = GlobalKey();
  final _kCards = GlobalKey();
  final _kMonth = GlobalKey();

  @override
  String get tourId => TourIds.insights;

  @override
  String get tutorialScope => 'insights';

  @override
  List<TutorialStep> tutorialSteps(AppLocalizations l10n) => [
    TutorialStep(key: _kBanner, title: l10n.tutorialInsightsBannerTitle, description: l10n.tutorialInsightsBannerDesc),
    TutorialStep(key: _kCards, title: l10n.tutorialInsightsCardTitle, description: l10n.tutorialInsightsCardDesc),
    TutorialStep(key: _kMonth, title: l10n.tutorialInsightsMonthTitle, description: l10n.tutorialInsightsMonthDesc),
  ];

  @override
  Widget build(BuildContext context) {
    final insights = ref.watch(insightsControllerProvider);
    // The insights list is a synchronous derivation over async upstream data;
    // while those resolve it would silently build from empty lists. Show a
    // skeleton until the sources that actually feed the cards are loaded.
    final isLoading =
        ref.watch(transactionsControllerProvider).isLoading || ref.watch(categoriesControllerProvider).isLoading;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final l10n = AppLocalizations.of(context);

    maybeStartTutorial();

    return Scaffold(
      appBar: AppBar(title: Text(l10n.insightsTitle), centerTitle: true),
      body: Column(
        children: [
          tutorialTarget(
            tutorialSteps(l10n)[2],
            tutorialScope,
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
              child: MonthSwitcher(),
            ),
          ),
          const Divider(height: 1),
          if (isLoading)
            const Expanded(child: ListSkeleton(rows: 3, showHeader: true))
          else
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  tutorialTarget(
                    tutorialSteps(l10n)[0],
                    tutorialScope,
                    StaggeredItem(
                      index: 0,
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [scheme.primary, Color.lerp(scheme.primary, scheme.tertiary, 0.45)!],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(AppRadii.xl),
                          boxShadow: [
                            BoxShadow(
                              color: scheme.primary.withValues(alpha: 0.25),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(AppRadii.md),
                              ),
                              child: const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 28),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.insightsAssistantTitle,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      color: scheme.onPrimary,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    l10n.insightsAssistantSubtitle,
                                    style: theme.textTheme.bodySmall?.copyWith(
                                      color: scheme.onPrimary.withValues(alpha: 0.9),
                                      height: 1.3,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  Row(
                    children: [
                      tutorialTarget(
                        tutorialSteps(l10n)[1],
                        tutorialScope,
                        Text(
                          l10n.insightsSectionAnalysesAlerts,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: scheme.primary,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      InfoHint(title: l10n.infoInsightsTitle, message: l10n.infoInsightsBody, size: 14),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (insights.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg, horizontal: AppSpacing.sm),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.insights_rounded, size: 20, color: scheme.onSurfaceVariant),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              l10n.insightsEmpty,
                              style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.35),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    for (var i = 0; i < insights.length; i++)
                      StaggeredItem(
                        index: i + 1,
                        child: _InsightCardView(item: insights[i]),
                      ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _InsightCardView extends StatelessWidget {
  const _InsightCardView({required this.item});
  final InsightCardData item;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    Color tintColor;
    Color bgTint;

    switch (item.severity) {
      case InsightSeverity.warning:
        tintColor = Colors.orange.shade800;
        bgTint = Colors.orange.withValues(alpha: 0.12);
        break;
      case InsightSeverity.success:
        // Follow the accent (Pro custom color), not a fixed green.
        tintColor = theme.colorScheme.primary;
        bgTint = theme.colorScheme.primary.withValues(alpha: 0.12);
        break;
      case InsightSeverity.info:
        tintColor = theme.colorScheme.primary;
        bgTint = theme.colorScheme.primary.withValues(alpha: 0.12);
        break;
    }

    final title = item.resolveTitle(l10n);
    final description = item.resolveDescription(l10n);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: AnimatedPressCard(
        pressedScale: 0.96,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: tintColor.withValues(alpha: 0.35), width: 1.5),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: bgTint, borderRadius: BorderRadius.circular(AppRadii.md)),
                child: Icon(item.icon, color: tintColor, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: item.severity == InsightSeverity.warning ? tintColor : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      description,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
