// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stable identifiers for every guided tour in the app. The shell "welcome"
/// walkthrough plus one short per-page tutorial for each first-visit screen.
class TourIds {
  const TourIds._();

  /// The interactive welcome walkthrough (bottom-nav spotlight) shown once,
  /// right after a brand-new user finishes onboarding.
  static const shell = 'shell';

  // Per-page first-visit tutorials. Dashboard is intentionally absent: it is
  // already covered by the [shell] welcome walkthrough.
  static const transactions = 'transactions';
  static const budget = 'budget';
  static const bills = 'bills';
  static const reports = 'reports';
  static const goals = 'goals';
  static const wallets = 'wallets';

  /// Every tour id — used when re-arming all tours from the Help screen.
  static const all = <String>[
    shell,
    transactions,
    budget,
    bills,
    reports,
    goals,
    wallets,
  ];
}

/// Immutable snapshot of the tutorial system.
///
/// [isNewUser] is only ever true for someone who completed onboarding in-app
/// (or explicitly asked to replay from Help). Existing users who upgrade keep
/// the default `false`, so tours never auto-appear for them — that is what
/// makes the tour show *once, for new users only* and never again on reopen.
class TutorialState {
  const TutorialState({
    this.loaded = false,
    this.isNewUser = false,
    this.seen = const <String>{},
  });

  /// Whether the persisted flags have finished loading. Auto-tours must wait
  /// for this so they never fire against a stale default.
  final bool loaded;

  /// Whether auto-tours are armed for this user.
  final bool isNewUser;

  /// Ids of tours already shown (never repeat).
  final Set<String> seen;

  /// A tour should auto-start when the flags are loaded, the user is new, and
  /// it has not been shown yet.
  bool shouldAutoShow(String id) => loaded && isNewUser && !seen.contains(id);

  TutorialState copyWith({
    bool? loaded,
    bool? isNewUser,
    Set<String>? seen,
  }) {
    return TutorialState(
      loaded: loaded ?? this.loaded,
      isNewUser: isNewUser ?? this.isNewUser,
      seen: seen ?? this.seen,
    );
  }
}

/// Owns the persisted tutorial progress: which tours were seen and whether the
/// current user is "new" (and therefore eligible for auto-tours).
final tutorialControllerProvider =
    NotifierProvider<TutorialController, TutorialState>(
        TutorialController.new);

class TutorialController extends Notifier<TutorialState> {
  static const _newUserKey = 'tutorial_new_user';
  static const _seenIdsKey = 'tutorial_seen_ids';

  /// Legacy single-bool flag from the previous version — migrated on load.
  static const _legacySeenKey = 'tutorial_seen';

  @override
  TutorialState build() {
    _load();
    return const TutorialState();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = (prefs.getStringList(_seenIdsKey) ?? const <String>[]).toSet();

    // Migrate the old boolean flag: if the previous "welcome tour seen" was
    // true, treat the shell tour as already seen so it never replays.
    if (prefs.getBool(_legacySeenKey) == true) {
      seen.add(TourIds.shell);
    }

    state = TutorialState(
      loaded: true,
      isNewUser: prefs.getBool(_newUserKey) ?? false,
      seen: seen,
    );
  }

  /// Marks [id] as seen so it never auto-starts again. Persists immediately, so
  /// closing the app right after a tour still records it (fixes the tour
  /// re-appearing on the next launch).
  Future<void> markSeen(String id) async {
    if (state.seen.contains(id)) return;
    final seen = {...state.seen, id};
    state = state.copyWith(seen: seen);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_seenIdsKey, seen.toList());
  }

  /// Arms every tour for a fresh run: flags the user as new and clears the seen
  /// set. Called when a brand-new user finishes onboarding, and again from the
  /// Help screen's "replay tutorial" action.
  Future<void> armTours() async {
    state = const TutorialState(
      loaded: true,
      isNewUser: true,
      seen: <String>{},
    );
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_newUserKey, true);
    await prefs.setStringList(_seenIdsKey, const <String>[]);
    // Drop the legacy flag so the migration can't re-mark the shell tour seen.
    await prefs.remove(_legacySeenKey);
  }
}

/// True while the shell welcome walkthrough is actively on screen. Per-page
/// tutorials watch this so they never pop a sheet over the running walkthrough
/// (the walkthrough mounts all four tab bodies as it "walks" the tabs).
final tutorialActiveProvider =
    NotifierProvider<TutorialActiveController, bool>(
        TutorialActiveController.new);

class TutorialActiveController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool active) => state = active;
}
