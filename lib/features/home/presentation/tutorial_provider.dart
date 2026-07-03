// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../profile/data/profile_repository.dart';

/// Stable identifiers for every guided tour in the app. The shell "welcome"
/// walkthrough plus one per-page tutorial for each first-visit screen.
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
  static const calendar = 'calendar';
  static const insights = 'insights';
  static const search = 'search';
  static const profile = 'profile';

  /// Every tour id — used when re-arming all tours from the Help screen.
  static const all = <String>[
    shell,
    transactions,
    budget,
    bills,
    reports,
    goals,
    wallets,
    calendar,
    insights,
    search,
    profile,
  ];
}

/// Immutable snapshot of the tutorial system.
///
/// [isNewUser] is only ever true for someone who completed onboarding in-app
/// (or explicitly asked to replay from Help). Existing users who upgrade keep
/// the default `false`, so tours never auto-appear for them — that is what
/// makes the tour show *once, for new users only* and never again on reopen.
class TutorialState {
  const TutorialState({this.loaded = false, this.isNewUser = false, this.seen = const <String>{}});

  /// Whether the profile (source of truth) has loaded. Auto-tours must wait for
  /// this so they never fire against a stale default.
  final bool loaded;

  /// Whether auto-tours are armed for this user (`profiles.tutorials_armed`).
  final bool isNewUser;

  /// Ids of tours already shown (`profiles.tutorials_seen`); never repeat.
  final Set<String> seen;

  /// A tour should auto-start when the profile is loaded, the user is armed, and
  /// it has not been shown yet.
  bool shouldAutoShow(String id) => loaded && isNewUser && !seen.contains(id);

  TutorialState copyWith({bool? loaded, bool? isNewUser, Set<String>? seen}) {
    return TutorialState(
      loaded: loaded ?? this.loaded,
      isNewUser: isNewUser ?? this.isNewUser,
      seen: seen ?? this.seen,
    );
  }
}

/// Owns tutorial progress. The source of truth is the user's Supabase profile
/// (`tutorials_seen` / `tutorials_armed`), read through [profileProvider] (which
/// is cached offline) and written through [ProfileRepository] (which queues +
/// syncs offline). Mutations update state optimistically so the UI reacts
/// instantly without waiting on a profile refetch.
final tutorialControllerProvider = NotifierProvider<TutorialController, TutorialState>(TutorialController.new);

class TutorialController extends Notifier<TutorialState> {
  @override
  TutorialState build() {
    final profile = ref.watch(profileProvider).asData?.value;
    if (profile == null) return const TutorialState();
    return TutorialState(loaded: true, isNewUser: profile.tutorialsArmed, seen: profile.tutorialsSeen.toSet());
  }

  ProfileRepository get _repo => ref.read(profileRepositoryProvider);

  /// Marks [id] as seen so it never auto-starts again. Updates state up-front
  /// (so a force-close right after can't make it re-appear) then persists.
  Future<void> markSeen(String id) async {
    if (state.seen.contains(id)) return;
    final seen = {...state.seen, id};
    state = state.copyWith(seen: seen);
    await _repo.setTutorialsSeen(seen.toList());
  }

  /// Arms every tour for a fresh run: flags the user as armed and clears the
  /// seen set. Called when a brand-new user finishes onboarding, and from the
  /// Help screen's "replay all" action.
  Future<void> armTours() async {
    state = const TutorialState(loaded: true, isNewUser: true, seen: <String>{});
    await _repo.setTutorialsArmed(true, seen: const <String>[]);
  }

  /// Replays a single tour: drops [id] from the seen set (and ensures the user
  /// is armed), so it fires again on the next visit to that screen.
  Future<void> resetOne(String id) async {
    final seen = {...state.seen}..remove(id);
    state = TutorialState(loaded: true, isNewUser: true, seen: seen);
    await _repo.setTutorialsArmed(true, seen: seen.toList());
  }
}

/// True while the shell welcome walkthrough is actively on screen. Per-page
/// tutorials watch this so they never pop a sheet over the running walkthrough
/// (the walkthrough mounts all four tab bodies as it "walks" the tabs).
final tutorialActiveProvider = NotifierProvider<TutorialActiveController, bool>(TutorialActiveController.new);

class TutorialActiveController extends Notifier<bool> {
  @override
  bool build() => false;

  void set(bool active) => state = active;
}
