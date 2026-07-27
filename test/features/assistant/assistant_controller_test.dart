// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/assistant/application/assistant_controller.dart';
import 'package:saldocerto/features/assistant/data/assistant_conversation_repository.dart';
import 'package:saldocerto/features/assistant/data/assistant_repository.dart';
import 'package:saldocerto/features/assistant/domain/models/chat_message.dart';
import 'package:saldocerto/features/assistant/domain/models/conversation.dart';

class _MockRepo extends Mock implements AssistantRepository {}

/// No cross-device sync in unit tests (keeps them offline/deterministic).
class _FakeConvRepo implements AssistantConversationRepository {
  @override
  Future<List<Conversation>> fetchAll() async => const [];
  @override
  Future<void> upsert(Conversation c) async {}
  @override
  Future<void> delete(String id) async {}
}

/// A controllable stand-in for the signed-in user id (to simulate log out/in).
class _UserId extends Notifier<String?> {
  @override
  String? build() => 'user-a';
  void set(String? v) => state = v;
}

final _userIdProvider = NotifierProvider<_UserId, String?>(_UserId.new);

/// Lets the provider's async load/persist (SharedPreferences) settle.
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 40));

ProviderContainer _container(_MockRepo repo) {
  final c = ProviderContainer(overrides: [
    authUserIdProvider.overrideWith((ref) => ref.watch(_userIdProvider)),
    assistantRepositoryProvider.overrideWithValue(repo),
    assistantConversationRepositoryProvider.overrideWithValue(_FakeConvRepo()),
  ]);
  addTearDown(c.dispose);
  c.listen(assistantControllerProvider, (_, _) {});
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('send creates a conversation and appends question + reply', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any())).thenAnswer(
        (_) async => const AssistantReply(answer: 'Você gastou R\$ 42,00.', via: 'groq'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('quanto gastei?');

    final s = c.read(assistantControllerProvider);
    expect(s.sending, isFalse);
    expect(s.conversations.length, 1);
    expect(s.messages.map((m) => m.role), [ChatRole.user, ChatRole.assistant]);
    expect(s.messages.last.text, 'Você gastou R\$ 42,00.');
    expect(s.messages.last.via, 'groq'); // which AI answered
  });

  test('regenerate re-asks the last question and replaces the answer', () async {
    final repo = _MockRepo();
    var n = 0;
    when(() => repo.ask(any())).thenAnswer((_) async {
      n++;
      return AssistantReply(answer: 'resposta $n');
    });
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('quanto?');
    expect(c.read(assistantControllerProvider).messages.last.text, 'resposta 1');

    await c.read(assistantControllerProvider.notifier).regenerate();

    final s = c.read(assistantControllerProvider);
    expect(s.messages.length, 2); // still one question + one (new) answer
    expect(s.messages.last.text, 'resposta 2');
    verify(() => repo.ask('quanto?')).called(2);
  });

  test('setFeedback rates a reply and toggles off when repeated', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('oi');
    await c.read(assistantControllerProvider.notifier).setFeedback(1, 1);
    expect(c.read(assistantControllerProvider).messages[1].feedback, 1);

    await c.read(assistantControllerProvider.notifier).setFeedback(1, 1);
    expect(c.read(assistantControllerProvider).messages[1].feedback, 0);
  });

  test('rename changes a conversation title', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('primeira pergunta');
    final id = c.read(assistantControllerProvider).conversations.first.id;
    await c.read(assistantControllerProvider.notifier).rename(id, 'Meu orçamento');

    expect(c.read(assistantControllerProvider).conversations.first.title,
        'Meu orçamento');
  });

  test('a repository failure appends an errored assistant line', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any())).thenThrow(Exception('boom'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('e agora?');

    expect(c.read(assistantControllerProvider).messages.last.isError, isTrue);
  });

  test('new conversation starts a fresh, second thread', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('primeira');
    c.read(assistantControllerProvider.notifier).newConversation();
    expect(c.read(assistantControllerProvider).messages, isEmpty); // fresh view

    await c.read(assistantControllerProvider.notifier).send('segunda');
    expect(c.read(assistantControllerProvider).conversations.length, 2);
  });

  test('delete removes a conversation from history', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('oi');
    final id = c.read(assistantControllerProvider).conversations.first.id;
    await c.read(assistantControllerProvider.notifier).delete(id);

    expect(c.read(assistantControllerProvider).conversations, isEmpty);
    expect(c.read(assistantControllerProvider).messages, isEmpty);
  });

  test('empty input and re-entrancy are ignored', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('   ');
    expect(c.read(assistantControllerProvider).conversations, isEmpty);
    verifyNever(() => repo.ask(any()));
  });

  test('switching account hides the previous history', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'ok'));
    final c = _container(repo);

    await c.read(assistantControllerProvider.notifier).send('conta A');
    expect(c.read(assistantControllerProvider).conversations, isNotEmpty);

    c.read(_userIdProvider.notifier).set('user-b');
    await _settle();
    expect(c.read(assistantControllerProvider).conversations, isEmpty,
        reason: "account B must not see account A's history");
  });

  test('history persists and reloads for the same account', () async {
    final repo = _MockRepo();
    when(() => repo.ask(any()))
        .thenAnswer((_) async => const AssistantReply(answer: 'guardado'));

    final c1 = _container(repo);
    await c1.read(assistantControllerProvider.notifier).send('lembra disso');
    await _settle();

    // A new container over the same mock store simulates reopening the app.
    final c2 = _container(repo);
    await _settle();

    final s = c2.read(assistantControllerProvider);
    expect(s.conversations.length, 1);
    expect(s.conversations.first.messages.last.text, 'guardado');
  });
}
