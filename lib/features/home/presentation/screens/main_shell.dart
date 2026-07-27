// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';

// Package imports:
import 'package:convex_bottom_bar/convex_bottom_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:quick_actions/quick_actions.dart';
import 'package:showcaseview/showcaseview.dart';

// Project imports:
import 'package:saldocerto/app/theme/app_theme.dart';
import 'package:saldocerto/core/ads/ad_banner.dart';
import 'package:saldocerto/core/analytics/analytics_service.dart';
import 'package:saldocerto/core/notifications/notification_service.dart';
import 'package:saldocerto/core/notifications/notifications_provider.dart';
import 'package:saldocerto/core/privacy/privacy_provider.dart';
import 'package:saldocerto/core/purchases/premium_access.dart';
import 'package:saldocerto/core/purchases/premium_controller.dart';
import 'package:saldocerto/core/security/app_lock_provider.dart';
import 'package:saldocerto/core/support/bug_report.dart';
import 'package:saldocerto/core/widgets/animations/animated_press_card.dart';
import 'package:saldocerto/core/widgets/app_drawer.dart';
import 'package:saldocerto/core/widgets/app_snackbar.dart';
import 'package:saldocerto/core/widgets/drawer/drawer_providers.dart';
import 'package:saldocerto/core/widgets/offline_banner.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/presentation/screens/categories_screen.dart';
import 'package:saldocerto/features/budget/presentation/widgets/category_form_sheet.dart';
import 'package:saldocerto/features/company/presentation/widgets/mode_switch_button.dart';
import 'package:saldocerto/features/dashboard/application/dashboard_providers.dart';
import 'package:saldocerto/features/dashboard/presentation/screens/dashboard_screen.dart';
import 'package:saldocerto/features/home/application/biometric_prompt_provider.dart';
import 'package:saldocerto/features/home/application/budget_method_prompt_provider.dart';
import 'package:saldocerto/features/home/application/first_transaction_provider.dart';
import 'package:saldocerto/features/home/application/plans_intro_provider.dart';
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/home/presentation/widgets/page_tutorial.dart';
import 'package:saldocerto/features/home/presentation/widgets/screen_tutorial.dart';
import 'package:saldocerto/features/profile/data/plan_mirror.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/recurring/application/recurring_controller.dart';
import 'package:saldocerto/features/recurring/presentation/screens/recurring_screen.dart';
import 'package:saldocerto/features/recurring/presentation/widgets/recurring_form_sheet.dart';
import 'package:saldocerto/features/settings/presentation/screens/plans_screen.dart';
import 'package:saldocerto/features/settings/presentation/screens/premium_screen.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/application/tx_templates_provider.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/features/transactions/domain/models/tx_template.dart';
import 'package:saldocerto/features/transactions/presentation/screens/transactions_screen.dart';
import 'package:saldocerto/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:saldocerto/features/widget/saldo_home_widget.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

/// The signed-in app shell: one Scaffold owning the drawer, app bar and the
/// convex bottom bar (4 tabs + a center "Lançar" action), with the four tab
/// bodies swapped in an AnimatedSwitcher.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key});

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> with TickerProviderStateMixin {
  int _index = 0;

  /// Drives the ConvexAppBar (5 slots: the 4 tabs + the center "Lançar"), kept
  /// in sync with [_index] so programmatic tab changes reflect in the bar.
  late final TabController _barController;

  /// Bar slot 2 is the center "Lançar" action; the 4 tabs map to slots 0,1,3,4.
  int _convexOf(int tab) => tab < 2 ? tab : tab + 1;
  int _tabOf(int slot) => slot < 2 ? slot : slot - 1;

  /// Drives the Dashboard's scroll so re-tapping the selected "Início" tab
  /// scrolls it back to the top (a common big-app gesture).
  final ScrollController _dashboardScroll = ScrollController();

  /// Home-screen quick action (long-press the launcher icon → "New transaction").
  static const _quickAddType = 'add_transaction';
  static const _quickTplPrefix = 'tpl_';
  final QuickActions _quickActions = const QuickActions();

  /// While the tour runs, the body shows this screen (so the tour can "walk"
  /// through the four tabs). The convex bar is always mounted (so all of its
  /// tab-icon showcase targets, including the center "Lançar", stay resolvable),
  /// and the AppBar selection stays anchored to the Dashboard — so no target
  /// unmounts mid-step. `null` means no tour running.
  int? _tourBodyIndex;

  /// Guards the welcome walkthrough so it is scheduled once per "armed" state.
  /// Reset whenever the tour is no longer pending, so replaying from Help works.
  bool _shellTourHandled = false;

  /// The walkthrough step currently on screen (0-based), tracked for the
  /// `tutorial_dismiss` analytics event (which step the user quit at).
  int _currentShellStep = 0;

  /// Guards the one-time 50/30/20 invite for existing users (who never see the
  /// first-run tour, so the post-onboarding nudge chain wouldn't reach them).
  bool _budgetPromptHandled = false;
  bool _saldoWidgetSeeded = false;

  // Showcase (first-run tutorial) targets. The AppBar, nav bar and FAB targets
  // are all mounted while the Dashboard tab is selected, which is where the
  // tour keeps the selection, so the whole sequence stays resolvable.
  final _welcomeKey = GlobalKey();
  final _menuKey = GlobalKey();
  final _hideBalanceKey = GlobalKey();
  final _tabDashboardKey = GlobalKey();
  final _tabTransactionsKey = GlobalKey();
  final _tabBudgetKey = GlobalKey();
  final _tabBillsKey = GlobalKey();
  final _fabKey = GlobalKey();
  final _doneKey = GlobalKey();

  /// Tour order — each step maps to the body screen shown behind its tooltip.
  late final List<GlobalKey> _tourSteps = [
    _welcomeKey,
    _menuKey,
    _hideBalanceKey,
    _tabDashboardKey,
    _tabTransactionsKey,
    _tabBudgetKey,
    _tabBillsKey,
    _fabKey,
    _doneKey,
  ];

  /// The body for [index]. Dashboard (0) is covered by the welcome walkthrough;
  /// the other three tabs each get a one-time first-visit tutorial for new users.
  Widget _pageFor(int index) {
    switch (index) {
      case 1:
        return PageTutorial(
          id: TourIds.transactions,
          contentBuilder: (l10n) => tutorialContentFor(TourIds.transactions, l10n)!,
          child: const TransactionsScreen(),
        );
      case 2:
        return PageTutorial(
          id: TourIds.budget,
          contentBuilder: (l10n) => tutorialContentFor(TourIds.budget, l10n)!,
          child: const CategoriesScreen(),
        );
      case 3:
        return PageTutorial(
          id: TourIds.bills,
          contentBuilder: (l10n) => tutorialContentFor(TourIds.bills, l10n)!,
          child: const RecurringScreen(),
        );
      default:
        return DashboardScreen(scrollController: _dashboardScroll);
    }
  }

  @override
  void initState() {
    super.initState();
    _barController = TabController(length: 5, vsync: this, initialIndex: _convexOf(_index));
    // Register the showcase controller for this scope. Targets resolve through
    // this service, so no ShowCaseWidget wrapper is needed. `onStart` reveals
    // the matching screen for each step; `onFinish`/`onDismiss` end the tour.
    ShowcaseView.register(
      autoPlay: false,
      enableAutoScroll: false,
      onStart: _onTourStepStart,
      onFinish: () {
        unawaited(ref.read(analyticsProvider).tutorialCompleted('shell'));
        _endTour();
      },
      onDismiss: (_) {
        unawaited(ref.read(analyticsProvider).tutorialDismissed('shell', _currentShellStep));
        _endTour();
      },
    );

    // Wire the launcher quick action (Android/iOS only). Registering the handler
    // here also delivers a cold-start shortcut once this shell is mounted, so a
    // tap on "New transaction" from the home screen opens the add sheet.
    if (!kIsWeb) {
      _quickActions.initialize((type) {
        if (!mounted) return;
        if (type == _quickAddType) {
          unawaited(showAddTransactionSheet(context));
        } else if (type.startsWith(_quickTplPrefix)) {
          _launchTemplate(type.substring(_quickTplPrefix.length));
        }
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _updateShortcuts(ref.read(txTemplatesProvider));
      });
    }

    // After the first frame: offer to report a previous crash, and wire the
    // provider side-effect listeners. Subscribing to a provider flushes the
    // graph; doing that during build can let the auth-scoped chain settle
    // mid-build → "setState during build". Post-frame + listenManual avoids it.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(_maybeOfferCrashReport());
      if (!kIsWeb) {
        // Keep the launcher shortcuts in sync with the favorites list.
        ref.listenManual<List<TxTemplate>>(txTemplatesProvider, (_, next) => _updateShortcuts(next));
      }
      ref.listenManual(recurringControllerProvider, (_, next) {
        if (next.hasValue) {
          ref.read(notificationPreferencesProvider.notifier).rescheduleIfEnabled();
        }
      });
      // Fire an immediate alert when a category newly crosses over its budget
      // (only for the current month, and only on the under→over transition).
      ref.listenManual(categorySpendProvider, (prev, next) {
        final prefs = ref.read(notificationPreferencesProvider);
        if (!prefs.enabled || !prefs.budgetAlertsEnabled) return;
        if (prev == null || !ref.read(isCurrentMonthProvider)) return;
        final wasOver = {
          for (final c in prev)
            if (c.overBudget) c.category.id,
        };
        for (final c in next) {
          if (c.overBudget && !wasOver.contains(c.category.id)) {
            unawaited(
              NotificationService.instance.showBudgetAlert(
                l10n: AppLocalizations.of(context),
                categoryName: c.category.name,
                spent: c.spent,
                limit: c.limit,
              ),
            );
          }
        }
      });
    });
  }

  /// If the last session ended in a crash, offers to email a report about it.
  Future<void> _maybeOfferCrashReport() async {
    final crash = await takeLastCrash();
    if (crash == null || !mounted) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.reportCrashPrompt),
        duration: const Duration(seconds: 8),
        action: SnackBarAction(
          label: l10n.reportSend,
          onPressed: () => unawaited(reportBug(crashDetails: crash)),
        ),
      ),
    );
  }

  /// Rebuilds the launcher shortcuts: the base "New transaction" plus the top
  /// 3 favorites (as `tpl_<id>`).
  void _updateShortcuts(List<TxTemplate> templates) {
    if (kIsWeb || !mounted) return;
    final l10n = AppLocalizations.of(context);
    unawaited(
      _quickActions.setShortcutItems([
        ShortcutItem(type: _quickAddType, localizedTitle: l10n.quickActionAdd),
        for (final t in templates.take(3)) ShortcutItem(type: '$_quickTplPrefix${t.id}', localizedTitle: t.label),
      ]),
    );
  }

  /// Logs the favorite [id] straight away (or opens the pre-filled sheet when it
  /// has no fixed amount / is missing).
  void _launchTemplate(String id) {
    TxTemplate? tpl;
    for (final t in ref.read(txTemplatesProvider)) {
      if (t.id == id) tpl = t;
    }
    if (tpl == null || tpl.amount <= 0) {
      unawaited(showAddTransactionSheet(context, template: tpl));
      return;
    }
    unawaited(
      ref
          .read(transactionsControllerProvider.notifier)
          .add(
            categoryId: tpl.type == TxType.expense ? tpl.categoryId : null,
            amount: tpl.amount,
            description: tpl.description,
            occurredOn: DateTime.now(),
            type: tpl.type,
            accountId: tpl.accountId,
            tags: tpl.tags,
          ),
    );
  }

  @override
  void dispose() {
    _dashboardScroll.dispose();
    _barController.dispose();
    ShowcaseView.get().unregister();
    super.dispose();
  }

  /// Handles a bottom-bar tap. Slot 2 is the center "Lançar" action; re-tapping
  /// the selected "Início" scrolls the Dashboard to the top; other taps switch tab.
  void _onBarTap(int slot) {
    if (slot == 2) {
      unawaited(showAddTransactionSheet(context));
      _barController.index = _convexOf(_index); // the center isn't a destination
      return;
    }
    final tab = _tabOf(slot);
    if (tab == _index && tab == 0 && _dashboardScroll.hasClients) {
      unawaited(_dashboardScroll.animateTo(0, duration: const Duration(milliseconds: 400), curve: Curves.easeOutCubic));
      return;
    }
    setState(() => _index = tab);
  }

  /// The convex bottom bar: 4 tabs + a center "Lançar" button (replaces the FAB).
  /// Each icon carries its showcase key so the first-run tour still resolves.
  Widget _buildBar(AppLocalizations l10n) {
    final scheme = Theme.of(context).colorScheme;

    Widget tabIcon(GlobalKey key, IconData data, String title, String desc) =>
        Showcase(key: key, title: title, description: desc, child: Icon(data));

    final items = <TabItem<dynamic>>[
      TabItem(
        icon: tabIcon(
          _tabDashboardKey,
          Icons.dashboard_rounded,
          l10n.tutorialTabDashboardTitle,
          l10n.tutorialTabDashboardDesc,
        ),
        title: l10n.homeTabDashboard,
      ),
      TabItem(
        icon: tabIcon(
          _tabTransactionsKey,
          Icons.receipt_long_rounded,
          l10n.tutorialTabTransactionsTitle,
          l10n.tutorialTabTransactionsDesc,
        ),
        title: l10n.homeTabTransactions,
      ),
      TabItem(
        icon: tabIcon(_fabKey, Icons.add_rounded, l10n.tutorialAddTitle, l10n.tutorialAddDesc),
        title: l10n.homeFabAdd,
      ),
      TabItem(
        icon: tabIcon(_tabBudgetKey, Icons.pie_chart_rounded, l10n.tutorialTabBudgetTitle, l10n.tutorialTabBudgetDesc),
        title: l10n.homeTabBudget,
      ),
      TabItem(
        icon: tabIcon(_tabBillsKey, Icons.event_repeat_rounded, l10n.tutorialTabBillsTitle, l10n.tutorialTabBillsDesc),
        title: l10n.homeTabBills,
      ),
    ];

    // Responsive font so the active-tab label fits one line on any screen width.
    final width = MediaQuery.of(context).size.width;
    final fontSize = width < 360 ? 10.0 : 11.0;

    final bar = ConvexAppBar(
      items: items,
      controller: _barController,
      style: TabStyle.reactCircle,
      height: 58,
      backgroundColor: scheme.surface,
      color: scheme.onSurfaceVariant,
      activeColor: scheme.primaryContainer,
      onTap: _onBarTap,
    );
    return StyleProvider(style: _ConvexBarStyle(fontSize), child: bar);
  }

  /// Screen shown behind the tooltip for each tour step. The tab steps reveal
  /// their own screen; everything else stays on the Dashboard.
  int _bodyForStep(GlobalKey key) {
    if (key == _tabTransactionsKey) return 1;
    if (key == _tabBudgetKey) return 2;
    if (key == _tabBillsKey) return 3;
    return 0;
  }

  /// Fired as each showcase step begins — swaps the body to reveal that tab's
  /// screen. Runs before the overlay measures the (AppBar/nav bar/FAB) target,
  /// and the body swap never moves those targets, so the overlay stays stable.
  void _onTourStepStart(int? index, GlobalKey key) {
    _currentShellStep = index ?? _currentShellStep;
    unawaited(ref.read(analyticsProvider).tutorialStep('shell', _currentShellStep));
    final body = _bodyForStep(key);
    if (mounted && _tourBodyIndex != body) {
      setState(() => _tourBodyIndex = body);
    }
  }

  /// Clears the tour override so the body follows the real selected tab again,
  /// then offers the one-time "make your first transaction" nudge.
  void _endTour() {
    ref.read(tutorialActiveProvider.notifier).set(false);
    if (mounted && _tourBodyIndex != null) {
      setState(() => _tourBodyIndex = null);
    }
    unawaited(_maybePromptFirstTransaction());
  }

  /// After the very first tour, gently guide the user into logging their first
  /// transaction: land on the Dashboard and open the add-transaction form. It
  /// is fully skippable (they can just close the sheet) and only ever fires
  /// once — a replay of the tutorial from Settings won't re-trigger it.
  ///
  /// Awaits the persisted flag first: reading its `null` loading state as "seen"
  /// would drop the nudge for a genuine new user when the tour ends before the
  /// async read settles (a fast skip on a cold start).
  Future<void> _maybePromptFirstTransaction() async {
    if (await ref.read(firstTransactionPromptProvider.notifier).ensureLoaded()) {
      return;
    }
    if (!mounted) return;
    await ref.read(firstTransactionPromptProvider.notifier).markSeen();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      if (_index != 0) {
        setState(() => _index = 0);
        _barController.index = 0;
      }
      await showAddTransactionSheet(context);
      // Offer the security lock, then the 50/30/20 method, then the plans page.
      if (mounted) await _maybePromptBiometric();
      if (mounted) await _maybePromptBudgetMethod();
      if (mounted) await _maybeShowPlansIntro();
    });
  }

  /// One-time offer, for new users, to turn on the biometric app lock that's
  /// already available in Settings › Privacy. Only shown when the device can
  /// actually do biometrics and the lock isn't already on; skippable and never
  /// shown again once seen.
  Future<void> _maybePromptBiometric() async {
    if (await ref.read(biometricPromptSeenProvider.notifier).ensureLoaded()) {
      return; // already seen
    }
    if (!mounted || ref.read(appLockEnabledProvider)) return; // already protected
    final available = await ref.read(biometricAvailableProvider.future);
    if (!available || !mounted) return;
    await ref.read(biometricPromptSeenProvider.notifier).markSeen();
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    final enable = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.fingerprint_rounded, size: 32),
        title: Text(l10n.biometricPromptTitle),
        content: Text(l10n.biometricPromptMessage),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.biometricPromptNotNow)),
          FilledButton(onPressed: () => Navigator.of(dialogContext).pop(true), child: Text(l10n.biometricPromptEnable)),
        ],
      ),
    );
    if (enable != true || !mounted) return;
    await ref.read(appLockEnabledProvider.notifier).setEnabled(true);
    if (mounted) showSuccessSnackBar(context, l10n.biometricPromptEnabled);
  }

  /// One-time invite, for existing users, to try the 50/30/20 method. Only when
  /// it isn't already on and the user has a salary. Accepting classifies the
  /// existing categories by heuristic (adjustable later) and turns it on.
  Future<void> _maybePromptBudgetMethod() async {
    if (await ref.read(budgetMethodPromptSeenProvider.notifier).ensureLoaded()) {
      return;
    }
    if (!mounted) return;
    final profile = ref.read(profileProvider).asData?.value;
    if (profile == null || profile.uses503020 || profile.monthlySalary <= 0) {
      return;
    }
    await ref.read(budgetMethodPromptSeenProvider.notifier).markSeen();
    if (!mounted) return;

    final l10n = AppLocalizations.of(context);
    final enable = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.pie_chart_outline_rounded, size: 32),
        title: Text(l10n.method503020PromptTitle),
        content: Text(l10n.method503020PromptMessage),
        actions: [
          TextButton(onPressed: () => Navigator.of(dialogContext).pop(false), child: Text(l10n.biometricPromptNotNow)),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.method503020PromptEnable),
          ),
        ],
      ),
    );
    if (enable != true || !mounted) return;
    await ref.read(categoriesControllerProvider.notifier).assignBucketsByHeuristic();
    await ref.read(profileRepositoryProvider).setBudgetMethod('m503020');
    ref.invalidate(profileProvider);
  }

  /// Offers the plans page a single time after onboarding (only for free users),
  /// then never again. Non-forcing: it's a normal pushed page the user can leave.
  Future<void> _maybeShowPlansIntro() async {
    if (await ref.read(plansIntroSeenProvider.notifier).ensureLoaded()) {
      return; // already seen
    }
    if (!mounted || ref.read(isPremiumProvider)) return;
    await ref.read(plansIntroSeenProvider.notifier).markSeen();
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const PlansScreen()));
  }

  /// Starts the interactive tour. Anchors the selection on the Dashboard (where
  /// every target is mounted), wires the navigation/skip controls, then kicks
  /// off the showcase after layout settles.
  void _startTutorial() {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    // Suppress per-page tutorials while the walkthrough walks the tab bodies.
    ref.read(tutorialActiveProvider.notifier).set(true);
    setState(() {
      _index = 0;
      _tourBodyIndex = 0;
    });
    _barController.index = 0;

    // Shared Next/Previous/Skip config (same builder the per-screen spotlights
    // use). No "back" on the welcome step; nothing to skip on the closing step.
    final showcase = ShowcaseView.get();
    configureTutorialActions(showcase, l10n, scheme, hidePrevOn: [_welcomeKey], hideSkipOn: [_doneKey]);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showcase.startShowCase(_tourSteps);
    });
    // Mark as seen right away so the tour never auto-replays on next launch.
    ref.read(tutorialControllerProvider.notifier).markSeen(TourIds.shell);
  }

  List<Widget> _actions() {
    final l10n = AppLocalizations.of(context);
    switch (_index) {
      case 0:
        return [
          Consumer(
            builder: (context, ref, _) {
              final isPrivate = ref.watch(privacyProvider);
              return Showcase(
                key: _hideBalanceKey,
                title: l10n.tutorialHideBalanceTitle,
                description: l10n.tutorialHideBalanceDesc,
                child: AnimatedPressCard(
                  child: IconButton(
                    tooltip: isPrivate ? l10n.homeShowValues : l10n.homeHideValues,
                    icon: Icon(isPrivate ? Icons.visibility_off_rounded : Icons.visibility_rounded),
                    onPressed: () => ref.read(privacyProvider.notifier).toggle(),
                  ),
                ),
              );
            },
          ),
        ];
      case 1:
        // Search lives inline in the transactions list (one search only), so the
        // app bar keeps no separate search action here.
        return const [];
      case 2:
        return [
          AnimatedPressCard(
            child: IconButton(
              tooltip: l10n.homeNewCategory,
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () {
                final container = ProviderScope.containerOf(context, listen: false);
                final ok = canAddCategory(
                  premium: container.read(premiumUnlockedProvider),
                  currentCount: container.read(categoriesControllerProvider).asData?.value.length ?? 0,
                );
                if (ensurePremiumAccess(context, allowed: ok)) {
                  showCategoryFormSheet(context);
                }
              },
            ),
          ),
        ];
      case 3:
        return [
          AnimatedPressCard(
            child: IconButton(
              tooltip: l10n.homeNewBill,
              icon: const Icon(Icons.add_circle_outline_rounded),
              onPressed: () => showRecurringFormSheet(context),
            ),
          ),
        ];
      default:
        return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    // Auto-start the welcome walkthrough for new users, and again when it is
    // re-armed from Help ("replay tutorial"). Uses watch + a reset guard so it
    // fires on the initial armed state (set during onboarding, before this
    // shell mounts) and on replay, but never twice for the same arming.
    final tutorial = ref.watch(tutorialControllerProvider);
    final walkthroughActive = ref.watch(tutorialActiveProvider);
    if (tutorial.shouldAutoShow(TourIds.shell) && !walkthroughActive) {
      if (!_shellTourHandled) {
        _shellTourHandled = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _startTutorial();
        });
      }
    } else {
      _shellTourHandled = false;
    }

    // Existing users skip the first-run tour, so the post-onboarding nudge chain
    // never reaches them — offer the 50/30/20 invite here instead (once, and only
    // when no tour is pending). New users still get it via the chain.
    if (!_budgetPromptHandled &&
        !tutorial.shouldAutoShow(TourIds.shell) &&
        !walkthroughActive &&
        ref.watch(profileProvider).asData?.value != null) {
      _budgetPromptHandled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _maybePromptBudgetMethod();
      });
    }

    // Keep the plan → profiles.plan mirror alive while signed in.
    ref.watch(planMirrorProvider);

    final l10n = AppLocalizations.of(context);
    final titles = [l10n.homeTabDashboard, l10n.homeTabTransactions, l10n.homeTabBudget, l10n.homeTabBills];

    // Mirror the current month's balance to the Android home-screen widget
    // whenever it (or the selected month) changes. No-op off Android; the label
    // is localized here where l10n is available.
    void pushSaldoWidget(double remaining, DateTime month) {
      unawaited(SaldoHomeWidget.push(remaining: remaining, month: month, saldoLabel: l10n.dashboardBalanceTitle));
    }

    ref.listen(remainingProvider, (_, next) {
      pushSaldoWidget(next, ref.read(selectedMonthProvider));
    });
    ref.listen(selectedMonthProvider, (_, next) {
      pushSaldoWidget(ref.read(remainingProvider), next);
    });
    // Seed once on the first build so an already-placed widget refreshes as soon
    // as the app opens, even if the balance doesn't change afterwards.
    if (!_saldoWidgetSeeded) {
      _saldoWidgetSeeded = true;
      pushSaldoWidget(ref.read(remainingProvider), ref.read(selectedMonthProvider));
    }

    // During the tour the body walks the tabs while the AppBar/nav/FAB stay on
    // the Dashboard; `displayIndex` is what the body currently shows.
    final displayIndex = _tourBodyIndex ?? _index;

    final firstName = (ref.watch(profileProvider).asData?.value.fullName ?? '').split(' ').first;
    final title = displayIndex == 0
        ? (firstName.isEmpty ? l10n.homeGreetingEmpty : l10n.homeGreeting(firstName))
        : titles[displayIndex];
    // Screen readers announce the clean text (no decorative emoji).
    final titleSemantics = displayIndex == 0 && firstName.isNotEmpty ? l10n.homeGreetingA11y(firstName) : title;

    return Scaffold(
      drawer: const AppDrawer(),
      // Clear the drawer's visual selection each time it opens, so a previously
      // tapped item isn't still highlighted on the next open.
      onDrawerChanged: (opened) {
        if (opened) ref.read(drawerSelectedProvider.notifier).clear();
      },
      appBar: AppBar(
        leading: Showcase(
          key: _menuKey,
          title: l10n.tutorialMenuTitle,
          description: l10n.tutorialMenuDesc,
          child: Builder(
            builder: (context) => IconButton(
              icon: const Icon(Icons.menu_rounded),
              tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
              onPressed: () => Scaffold.of(context).openDrawer(),
            ),
          ),
        ),
        title: Showcase(
          key: _welcomeKey,
          title: l10n.tutorialWelcomeTitle,
          description: l10n.tutorialWelcomeDesc,
          child: Text(
            title,
            semanticsLabel: titleSemantics,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        actions: [..._actions(), const ModeSwitchButton()],
      ),
      body: Column(
        children: [
          // Offline/sync strip. As an always-mounted child it also keeps the
          // sync controller (and thus its login/connectivity triggers) alive.
          const OfflineBanner(),
          Expanded(
            child: AnimatedSwitcher(
              duration: AppMotion.slow,
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.03),
                    end: Offset.zero,
                  ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
                  child: child,
                ),
              ),
              child: KeyedSubtree(key: ValueKey(displayIndex), child: _pageFor(displayIndex)),
            ),
          ),
          // Bottom ad banner (hidden for premium users / when unavailable).
          const AdBanner(),
        ],
      ),
      bottomNavigationBar: Showcase(
        key: _doneKey,
        title: l10n.tutorialDoneTitle,
        description: l10n.tutorialDoneDesc,
        // The whole bar is the target for the closing "all set" step.
        targetShapeBorder: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(AppRadii.lg))),
        child: _buildBar(l10n),
      ),
    );
  }
}

/// Keeps the package's *default* reactCircle geometry (so the active icon rides
/// up into the circle and the convex bump keeps its proper shape) while only
/// shrinking the tab labels so long titles like "Lançamentos" fit one line — in
/// reactCircle every tab shows its label, not just the active one. These three
/// sizes mirror the package's `InternalStyle`
/// (`iconSize=null`, `activeIconSize=ACTION_INNER_BUTTON_SIZE=40`,
/// `activeIconMargin=(ACTION_LAYOUT_SIZE-ACTION_INNER_BUTTON_SIZE)/4=5`); diverging
/// from them distorts `layoutSize = activeIconMargin*4 + activeIconSize` and the
/// convex curve. Only [textStyle] is customized.
class _ConvexBarStyle extends StyleHook {
  _ConvexBarStyle(this.fontSize);

  final double fontSize;

  @override
  double? get iconSize => null; // fallback to IconTheme (~24), like the default

  @override
  double get activeIconSize => 40; // ACTION_INNER_BUTTON_SIZE

  @override
  double get activeIconMargin => 5; // (ACTION_LAYOUT_SIZE - ACTION_INNER_BUTTON_SIZE) / 4

  @override
  TextStyle textStyle(Color color, String? fontFamily) =>
      TextStyle(fontSize: fontSize, color: color, fontFamily: fontFamily, fontWeight: FontWeight.w600);
}
