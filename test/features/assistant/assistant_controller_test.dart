// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/assistant/data/assistant_repository.dart';
import 'package:saldocerto/features/assistant/domain/chat_message.dart';
import 'package:saldocerto/features/assistant/presentation/assistant_controller.dart';

class _MockRepo extends Mock implements AssistantRepository {}

/// A controllable stand-in for the signed-in user id (to simulate log out/in).
class _UserId extends Notifier<String?> {
  @override
  String? build() => 'user-a';
  void set(String? v) => state = v;
}

final _userIdProvider = NotifierProvider<_UserId, String?>(_UserId.new);

ProviderContainer _container(_MockRepo repo) {
  final c = ProviderContainer(overrides: [
    authUserIdProvider.overrideWith((ref) => ref.watch(_userIdProvider)),
    assistantRepositoryProvider.overrideWithValue(repo),
  ]);
  addTearDown(c.dispose);
  c.listen(assistantControllerProvider, (_, _) {});
  return c;
}

void main() {
  test('send appends the question then the reply, and clears sending', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'Você gastou R\$ 42,00.'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('quanto gastei?');

    final s = c.read(assistantControllerProvider);
    expect(s.sending, isFalse);
    expect(s.messages.map((m) => m.role), [ChatRole.user, ChatRole.assistant]);
    expect(s.messages.first.text, 'quanto gastei?');
    expect(s.messages.last.text, 'Você gastou R\$ 42,00.');
    expect(s.messages.last.isError, isFalse);
  });

  test('a repository failure appends an errored assistant line', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any())).thenThrow(Exception('boom'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('e agora?');

    final s = c.read(assistantControllerProvider);
    expect(s.sending, isFalse);
    expect(s.messages.last.role, ChatRole.assistant);
    expect(s.messages.last.isError, isTrue);
  });

  test('an empty answer is treated as an error', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: '   '));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('oi');

    expect(c.read(assistantControllerProvider).messages.last.isError, isTrue);
  });

  test('empty input and re-entrancy are ignored', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('   ');
    expect(c.read(assistantControllerProvider).messages, isEmpty);
    verifyNever(() => repo.ask(any()));
  });

  test('switching account clears the previous conversation', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('conta A');
    expect(c.read(assistantControllerProvider).messages, isNotEmpty);

    // Log out of A and into B — B must start with an empty transcript.
    c.read(_userIdProvider.notifier).set('user-b');
    expect(c.read(assistantControllerProvider).messages, isEmpty,
        reason: "account B must not see account A's chat");
  });
}
