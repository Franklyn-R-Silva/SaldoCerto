// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/features/home/application/tutorial_provider.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/profile/domain/models/profile.dart';

class _MockProfileRepo extends Mock implements ProfileRepository {}

Profile _profile({bool armed = true, List<String> seen = const []}) =>
    Profile(id: 'u1', monthlySalary: 1000, tutorialsArmed: armed, tutorialsSeen: seen);

ProviderContainer _container(Profile p, ProfileRepository repo) {
  final c = ProviderContainer(
    overrides: [
      profileProvider.overrideWith((ref) => Future.value(p)),
      profileRepositoryProvider.overrideWithValue(repo),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  setUpAll(() => registerFallbackValue(<String>[]));

  group('TutorialState.shouldAutoShow', () {
    test('true only when loaded, armed and unseen', () {
      const s = TutorialState(loaded: true, isNewUser: true, seen: {'shell'});
      expect(s.shouldAutoShow('budget'), isTrue);
      expect(s.shouldAutoShow('shell'), isFalse); // already seen
    });

    test('never fires for a non-armed (existing) user', () {
      const s = TutorialState(loaded: true, isNewUser: false, seen: {});
      expect(s.shouldAutoShow('budget'), isFalse);
    });

    test('waits until the profile is loaded', () {
      const s = TutorialState(loaded: false, isNewUser: true, seen: {});
      expect(s.shouldAutoShow('budget'), isFalse);
    });
  });

  group('TutorialController', () {
    test('derives armed/seen from the profile', () async {
      final c = _container(_profile(armed: true, seen: ['shell']), _MockProfileRepo());
      await c.read(profileProvider.future);
      final s = c.read(tutorialControllerProvider);
      expect(s.loaded, isTrue);
      expect(s.isNewUser, isTrue);
      expect(s.seen, {'shell'});
    });

    test('markSeen adds the id and persists it', () async {
      final repo = _MockProfileRepo();
      when(() => repo.setTutorialsSeen(any())).thenAnswer((_) async {});
      final c = _container(_profile(seen: ['shell']), repo);
      await c.read(profileProvider.future);

      await c.read(tutorialControllerProvider.notifier).markSeen('budget');

      expect(c.read(tutorialControllerProvider).seen, {'shell', 'budget'});
      verify(() => repo.setTutorialsSeen(['shell', 'budget'])).called(1);
    });

    test('markSeen is a no-op when already seen', () async {
      final repo = _MockProfileRepo();
      final c = _container(_profile(seen: ['budget']), repo);
      await c.read(profileProvider.future);

      await c.read(tutorialControllerProvider.notifier).markSeen('budget');

      verifyNever(() => repo.setTutorialsSeen(any()));
    });

    test('armTours arms the user and clears the seen set', () async {
      final repo = _MockProfileRepo();
      when(() => repo.setTutorialsArmed(any(), seen: any(named: 'seen'))).thenAnswer((_) async {});
      final c = _container(_profile(armed: false, seen: ['shell', 'budget']), repo);
      await c.read(profileProvider.future);

      await c.read(tutorialControllerProvider.notifier).armTours();

      final s = c.read(tutorialControllerProvider);
      expect(s.isNewUser, isTrue);
      expect(s.seen, isEmpty);
      verify(() => repo.setTutorialsArmed(true, seen: const [])).called(1);
    });

    test('resetOne drops a single tour and re-arms', () async {
      final repo = _MockProfileRepo();
      when(() => repo.setTutorialsArmed(any(), seen: any(named: 'seen'))).thenAnswer((_) async {});
      final c = _container(_profile(armed: true, seen: ['shell', 'budget']), repo);
      await c.read(profileProvider.future);

      await c.read(tutorialControllerProvider.notifier).resetOne('budget');

      final s = c.read(tutorialControllerProvider);
      expect(s.seen.contains('budget'), isFalse);
      expect(s.seen.contains('shell'), isTrue);
      expect(s.isNewUser, isTrue);
      verify(() => repo.setTutorialsArmed(true, seen: ['shell'])).called(1);
    });
  });
}
