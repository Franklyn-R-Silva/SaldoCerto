// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../home/presentation/page_tutorial.dart';
import '../../home/presentation/tutorial_provider.dart';
import '../data/help_ai_repository.dart';
import 'help_navigation.dart';

/// A frequently-asked question with its answer.
typedef _Faq = ({String question, String answer});

/// A written guide entry describing one app feature.
typedef _Guide = ({IconData icon, String title, String body});

/// Per-page tutorials offered for replay in the Help screen (Dashboard is
/// covered by the interactive walkthrough, so it is not listed here).
const _pageTours = <String>[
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

/// Full-screen Help Center: a searchable FAQ, a written guide of every app
/// feature, and a shortcut to replay the interactive tutorial.
class HelpScreen extends ConsumerStatefulWidget {
  const HelpScreen({super.key});

  @override
  ConsumerState<HelpScreen> createState() => _HelpScreenState();
}

class _HelpScreenState extends ConsumerState<HelpScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Lowercases and strips common accents so search is diacritic-insensitive
  /// (e.g. "orcamento" matches "orçamento").
  String _normalize(String s) {
    s = s.toLowerCase();
    const from = 'áàâãäéèêëíìîïóòôõöúùûüçñ';
    const to = 'aaaaaeeeeiiiiooooouuuucn';
    final buffer = StringBuffer();
    for (final ch in s.split('')) {
      final i = from.indexOf(ch);
      buffer.write(i >= 0 ? to[i] : ch);
    }
    return buffer.toString();
  }

  bool _matches(String text) => _query.isEmpty || _normalize(text).contains(_normalize(_query));

  void _replayTutorial() {
    // Return to the shell, then re-arm every tour — MainShell picks up the
    // armed state and restarts the welcome walkthrough, and each page shows its
    // tutorial again on the next first visit.
    Navigator.of(context).popUntil((route) => route.isFirst);
    ref.read(tutorialControllerProvider.notifier).armTours();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    final faqs = <_Faq>[
      (question: l10n.helpFaqSalaryQ, answer: l10n.helpFaqSalaryA),
      (question: l10n.helpFaqBalanceQ, answer: l10n.helpFaqBalanceA),
      (question: l10n.helpFaqCategoriesQ, answer: l10n.helpFaqCategoriesA),
      (question: l10n.helpFaqAddTxQ, answer: l10n.helpFaqAddTxA),
      (question: l10n.helpFaqRecurringQ, answer: l10n.helpFaqRecurringA),
      (question: l10n.helpFaqWalletsQ, answer: l10n.helpFaqWalletsA),
      (question: l10n.helpFaqGoalsQ, answer: l10n.helpFaqGoalsA),
      (question: l10n.helpFaqNotificationsQ, answer: l10n.helpFaqNotificationsA),
      (question: l10n.helpFaqPrivacyQ, answer: l10n.helpFaqPrivacyA),
      (question: l10n.helpFaqLanguageQ, answer: l10n.helpFaqLanguageA),
      (question: l10n.helpFaqReportsQ, answer: l10n.helpFaqReportsA),
      (question: l10n.helpFaqSecurityQ, answer: l10n.helpFaqSecurityA),
    ];

    final guides = <_Guide>[
      (icon: Icons.dashboard_rounded, title: l10n.helpGuideDashboardTitle, body: l10n.helpGuideDashboardBody),
      (icon: Icons.receipt_long_rounded, title: l10n.helpGuideTransactionsTitle, body: l10n.helpGuideTransactionsBody),
      (icon: Icons.pie_chart_rounded, title: l10n.helpGuideBudgetTitle, body: l10n.helpGuideBudgetBody),
      (icon: Icons.event_repeat_rounded, title: l10n.helpGuideRecurringTitle, body: l10n.helpGuideRecurringBody),
      (icon: Icons.account_balance_wallet_rounded, title: l10n.helpGuideWalletsTitle, body: l10n.helpGuideWalletsBody),
      (icon: Icons.savings_rounded, title: l10n.helpGuideGoalsTitle, body: l10n.helpGuideGoalsBody),
      (icon: Icons.bar_chart_rounded, title: l10n.helpGuideReportsTitle, body: l10n.helpGuideReportsBody),
      (
        icon: Icons.notifications_active_rounded,
        title: l10n.helpGuideNotificationsTitle,
        body: l10n.helpGuideNotificationsBody,
      ),
      (icon: Icons.privacy_tip_rounded, title: l10n.helpGuidePrivacyTitle, body: l10n.helpGuidePrivacyBody),
      (icon: Icons.settings_rounded, title: l10n.helpGuideSettingsTitle, body: l10n.helpGuideSettingsBody),
    ];

    final visibleFaqs = faqs.where((f) => _matches('${f.question} ${f.answer}')).toList(growable: false);
    final visibleGuides = guides.where((g) => _matches('${g.title} ${g.body}')).toList(growable: false);
    final hasResults = visibleFaqs.isNotEmpty || visibleGuides.isNotEmpty;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.helpTitle), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.sm),
            child: TextField(
              controller: _searchController,
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.helpSearchHint,
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
                filled: true,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppRadii.lg), borderSide: BorderSide.none),
              ),
            ),
          ),
          Expanded(
            child: !hasResults
                ? _NoResults(query: _query)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xl),
                    children: [
                      if (_query.isEmpty) ...[
                        Text(
                          l10n.helpSubtitle,
                          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.4),
                        ),
                        const SizedBox(height: AppSpacing.md),
                        const _HelpAiCard(),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      if (visibleFaqs.isNotEmpty) ...[
                        _SectionHeader(l10n.helpFaqSection),
                        const SizedBox(height: AppSpacing.sm),
                        ...visibleFaqs.map((f) => _FaqTile(faq: f)),
                        const SizedBox(height: AppSpacing.lg),
                      ],
                      if (visibleGuides.isNotEmpty) ...[
                        _SectionHeader(l10n.helpGuideSection),
                        const SizedBox(height: AppSpacing.sm),
                        ...visibleGuides.map((g) => _GuideCard(guide: g)),
                      ],
                      if (_query.isEmpty) ...[
                        const SizedBox(height: AppSpacing.lg),
                        _SectionHeader(l10n.helpPageTutorialsSection),
                        const SizedBox(height: AppSpacing.sm),
                        for (final id in _pageTours) _PageTutorialTile(id: id),
                        const SizedBox(height: AppSpacing.md),
                        FilledButton.tonalIcon(
                          onPressed: _replayTutorial,
                          icon: const Icon(Icons.school_rounded),
                          label: Text(l10n.helpReplayTutorial),
                          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// A tappable row that previews one page's tutorial on demand, plus a "watch
/// again" action that re-arms it so its in-context version fires on the next
/// visit to that screen.
/// "Ask the AI about the app": a text field + send, answering how-to questions
/// via the `help` Edge Function (no personal data). Self-contained state.
class _HelpAiCard extends ConsumerStatefulWidget {
  const _HelpAiCard();

  @override
  ConsumerState<_HelpAiCard> createState() => _HelpAiCardState();
}

class _HelpAiCardState extends ConsumerState<_HelpAiCard> {
  final _controller = TextEditingController();
  String? _answer;
  String? _screen;
  bool _busy = false;
  bool _error = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _ask() async {
    final q = _controller.text.trim();
    if (q.isEmpty || _busy) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = false;
      _answer = null;
      _screen = null;
    });
    try {
      final res = await ref.read(helpAiRepositoryProvider).ask(q);
      if (mounted) {
        setState(() {
          _answer = res.answer;
          _screen = res.screen;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _error = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.smart_toy_rounded, size: 20, color: scheme.primary),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(l10n.helpAiTitle,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(l10n.helpAiSubtitle,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: scheme.onSurfaceVariant)),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _controller,
            textInputAction: TextInputAction.send,
            onSubmitted: (_) => _ask(),
            decoration: InputDecoration(
              hintText: l10n.helpAiHint,
              filled: true,
              fillColor: scheme.surface,
              border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  borderSide: BorderSide.none),
              suffixIcon: _busy
                  ? const Padding(
                      padding: EdgeInsets.all(12),
                      child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                    )
                  : IconButton(
                      icon: const Icon(Icons.send_rounded), onPressed: _ask),
            ),
          ),
          if (_answer != null && _answer!.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            SelectableText(_answer!,
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.4)),
          ],
          if (_screen != null)
            Builder(builder: (context) {
              final dest = helpDestinationFor(_screen!, l10n);
              if (dest == null) return const SizedBox.shrink();
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    onPressed: () => dest.open(context),
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: Text(dest.label),
                  ),
                ),
              );
            }),
          if (_error) ...[
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.helpAiError,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: AppColors.expense)),
          ],
        ],
      ),
    );
  }
}

class _PageTutorialTile extends ConsumerWidget {
  const _PageTutorialTile({required this.id});

  final String id;

  Future<void> _replayInContext(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await ref.read(tutorialControllerProvider.notifier).resetOne(id);
    messenger.showSnackBar(SnackBar(content: Text(l10n.helpReplayOneScheduled)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final content = tutorialContentFor(id, l10n)!;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppRadii.sm),
          ),
          child: Icon(content.icon, color: scheme.primary, size: 20),
        ),
        title: Text(content.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: l10n.helpReplayOne,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => _replayInContext(context, ref),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
        onTap: () => showPageTutorialSheet(context, content),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.label);
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      label.toUpperCase(),
      style: theme.textTheme.labelMedium?.copyWith(
        color: theme.colorScheme.primary,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.8,
      ),
    );
  }
}

class _FaqTile extends StatelessWidget {
  const _FaqTile({required this.faq});
  final _Faq faq;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        // Remove the default ExpansionTile divider lines.
        data: theme.copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          title: Text(faq.question, style: const TextStyle(fontWeight: FontWeight.w700)),
          childrenPadding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.md),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [Text(faq.answer, style: theme.textTheme.bodyMedium?.copyWith(height: 1.5))],
        ),
      ),
    );
  }
}

class _GuideCard extends StatelessWidget {
  const _GuideCard({required this.guide});
  final _Guide guide;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(AppRadii.sm),
              ),
              child: Icon(guide.icon, color: scheme.primary, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(guide.title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(
                    guide.body,
                    style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 56, color: scheme.onSurfaceVariant),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.helpNoResults(query),
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
