// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/supabase/supabase_providers.dart';
import '../data/assistant_repository.dart';
import '../domain/chat_message.dart';

/// The chat transcript plus whether a reply is in flight.
class AssistantState {
  const AssistantState({this.messages = const [], this.sending = false});

  final List<ChatMessage> messages;
  final bool sending;

  AssistantState copyWith({List<ChatMessage>? messages, bool? sending}) =>
      AssistantState(
        messages: messages ?? this.messages,
        sending: sending ?? this.sending,
      );
}

final assistantControllerProvider =
    NotifierProvider<AssistantController, AssistantState>(
        AssistantController.new);

/// Drives the "Pergunte ao SaldoCerto" chat: appends the user's question, calls
/// the [AssistantRepository] (the `ask` Edge Function), then appends the reply.
class AssistantController extends Notifier<AssistantState> {
  @override
  AssistantState build() {
    // Reset the conversation when the signed-in account changes, so one account's
    // chat never carries over to another on a shared device (see CLAUDE.md §
    // "Account isolation").
    ref.watch(authUserIdProvider);
    return const AssistantState();
  }

  /// Sends [question] and appends the reply. No-ops on empty input or while a
  /// previous request is still in flight (so double-taps don't duplicate).
  Future<void> send(String question) async {
    final q = question.trim();
    if (q.isEmpty || state.sending) return;

    state = state.copyWith(
      messages: [...state.messages, ChatMessage(role: ChatRole.user, text: q)],
      sending: true,
    );

    try {
      final reply = await ref.read(assistantRepositoryProvider).ask(q);
      final answer = reply.answer.trim();
      state = state.copyWith(
        messages: [
          ...state.messages,
          ChatMessage(
            role: ChatRole.assistant,
            text: answer,
            isError: answer.isEmpty, // empty answer → treat as a failure
          ),
        ],
        sending: false,
      );
    } catch (_) {
      // The friendly, localized text is rendered by the UI from [isError].
      state = state.copyWith(
        messages: [
          ...state.messages,
          const ChatMessage(role: ChatRole.assistant, text: '', isError: true),
        ],
        sending: false,
      );
    }
  }

  /// Clears the transcript (e.g. a "new conversation" action).
  void clear() => state = const AssistantState();
}
