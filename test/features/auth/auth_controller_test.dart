// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/core/error/failure.dart';
import 'package:saldocerto/features/auth/data/auth_repository.dart';
import 'package:saldocerto/features/auth/presentation/auth_controller.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository repo;

  setUp(() => repo = MockAuthRepository());

  ProviderContainer makeContainer() {
    final container = ProviderContainer(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('signIn success: no error and repo called with args', () async {
    when(() => repo.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenAnswer((_) async {});

    final container = makeContainer();
    await container.read(authControllerProvider.future);

    final ok = await container
        .read(authControllerProvider.notifier)
        .signIn('user@test.com', 'secret');

    expect(ok, isTrue);
    expect(container.read(authControllerProvider).hasError, isFalse);
    verify(() => repo.signInWithEmail(
          email: 'user@test.com',
          password: 'secret',
        )).called(1);
  });

  test('signIn failure: returns false and surfaces error state', () async {
    when(() => repo.signInWithEmail(
          email: any(named: 'email'),
          password: any(named: 'password'),
        )).thenThrow(const AuthFailure('E-mail ou senha inválidos.'));

    final container = makeContainer();
    await container.read(authControllerProvider.future);

    final ok = await container
        .read(authControllerProvider.notifier)
        .signIn('user@test.com', 'wrong');

    expect(ok, isFalse);
    final state = container.read(authControllerProvider);
    expect(state.hasError, isTrue);
    expect(state.error, isA<AuthFailure>());
  });
}
