// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import '../../../core/session/user_scoped_prefs.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../data/assistant_repository.dart';
import '../domain/chat_message.dart';
import '../domain/conversation.dart';

/// The assistant's saved conversations, the one currently open, and whether a
/// reply is in flight.
class AssistantState {
  const AssistantState({
    this.conversations = const [],
    this.currentId,
    this.sending = false,
  });

  /// Newest first.
  final List<Conversation> conversations;
  final String? currentId;
  final bool sending;

  Conversation? get current {
    for (final c in conversations) {
      if (c.id == currentId) return c;
    }
    return null;
  }

  /// Messages of the open conversation (empty when none is open).
  List<ChatMessage> get messages => current?.messages ?? const [];

  AssistantState copyWith({
    List<Conversation>? conversations,
    String? currentId,
    bool? sending,
    bool clearCurrent = false,
  }) =>
      AssistantState(
        conversations: conversations ?? this.conversations,
        currentId: clearCurrent ? null : (currentId ?? this.currentId),
        sending: sending ?? this.sending,
      );
}

final assistantControllerProvider =
    NotifierProvider<AssistantController, AssistantState>(
        AssistantController.new);

/// Drives "Pergunte ao SaldoCerto": keeps a per-account history of conversations
/// (persisted on the device), the open thread, and sends questions to the `ask`
/// Edge Function.
class AssistantController extends Notifier<AssistantState> {
  static const _base = 'assistant_conversations';
  static const _uuid = Uuid();

  /// SharedPreferences key for the signed-in account, or null when signed out.
  String? _key;

  @override
  AssistantState build() {
    // Re-key (and reload) on account change so one account's history never shows
    // to another on a shared device (see CLAUDE.md § "Account isolation").
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return const AssistantState();
    _load();
    return const AssistantState();
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(key);
    // Ignore a late load that resolved after the account changed, or if the user
    // already started typing/loading in the new session.
    if (_key != key || raw == null || state.conversations.isNotEmpty) return;
    try {
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      state = state.copyWith(conversations: list.map(Conversation.fromJson).toList());
    } catch (_) {
      // Corrupt store — ignore and start fresh.
    }
  }

  Future<void> _persist() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        key, jsonEncode(state.conversations.map((c) => c.toJson()).toList()));
  }

  String _titleFrom(String q) => q.length <= 40 ? q : '${q.substring(0, 40)}…';

  /// Replaces the open conversation's messages and moves it to the top.
  void _setCurrentMessages(List<ChatMessage> msgs, {String? title}) {
    final id = state.currentId;
    if (id == null) return;
    Conversation? cur;
    final rest = <Conversation>[];
    for (final c in state.conversations) {
      if (c.id == id) {
        cur = c;
      } else {
        rest.add(c);
      }
    }
    if (cur == null) return;
    final updated =
        cur.copyWith(messages: msgs, updatedAt: DateTime.now(), title: title);
    state = state.copyWith(conversations: [updated, ...rest]);
  }

  /// Start a fresh conversation (created on the first message).
  void newConversation() => state = state.copyWith(clearCurrent: true);

  /// Open a saved conversation by id.
  void select(String id) => state = state.copyWith(currentId: id);

  /// Delete a conversation from the history.
  Future<void> delete(String id) async {
    state = AssistantState(
      conversations: state.conversations.where((c) => c.id != id).toList(),
      currentId: state.currentId == id ? null : state.currentId,
      sending: state.sending,
    );
    await _persist();
  }

  /// Rename a conversation in the history.
  Future<void> rename(String id, String title) async {
    final t = title.trim();
    if (t.isEmpty) return;
    state = state.copyWith(
      conversations: state.conversations
          .map((c) => c.id == id ? c.copyWith(title: t) : c)
          .toList(),
    );
    await _persist();
  }

  /// Rate the assistant message at [index] of the open conversation: `1` 👍,
  /// `-1` 👎; tapping the active rating again clears it. Kept in place (no
  /// reorder), unlike a new message.
  Future<void> setFeedback(int index, int value) async {
    final id = state.currentId;
    if (id == null) return;
    final convs = [...state.conversations];
    final ci = convs.indexWhere((c) => c.id == id);
    if (ci < 0) return;
    final msgs = [...convs[ci].messages];
    if (index < 0 || index >= msgs.length) return;
    final newVal = msgs[index].feedback == value ? 0 : value;
    msgs[index] = msgs[index].copyWith(feedback: newVal);
    convs[ci] = convs[ci].copyWith(messages: msgs);
    state = state.copyWith(conversations: convs);
    await _persist();
  }

  /// Calls the assistant for [q] and appends its reply to the open conversation.
  Future<void> _ask(String q) async {
    state = state.copyWith(sending: true);
    try {
      final reply = await ref.read(assistantRepositoryProvider).ask(q);
      final answer = reply.answer.trim();
      _setCurrentMessages([
        ...state.messages,
        ChatMessage(
          role: ChatRole.assistant,
          text: answer,
          isError: answer.isEmpty,
          via: reply.via,
        ),
      ]);
    } catch (_) {
      _setCurrentMessages([
        ...state.messages,
        const ChatMessage(role: ChatRole.assistant, text: '', isError: true),
      ]);
    }
    state = state.copyWith(sending: false);
    await _persist();
  }

  /// Sends [question], appending it and the reply to the open conversation
  /// (creating one on the first message). No-ops on empty input or while a
  /// previous request is still in flight.
  Future<void> send(String question) async {
    final q = question.trim();
    if (q.isEmpty || state.sending) return;

    // Ensure an open conversation exists.
    if (state.currentId == null) {
      final conv = Conversation(
        id: _uuid.v4(),
        title: _titleFrom(q),
        updatedAt: DateTime.now(),
      );
      state = state.copyWith(
        conversations: [conv, ...state.conversations],
        currentId: conv.id,
      );
    }

    final firstMessage = state.messages.isEmpty;
    _setCurrentMessages(
      [...state.messages, ChatMessage(role: ChatRole.user, text: q)],
      title: firstMessage ? _titleFrom(q) : null,
    );
    await _ask(q);
  }

  /// Re-asks the last question, replacing the last answer (a "regenerate").
  Future<void> regenerate() async {
    if (state.sending) return;
    final msgs = state.messages;
    String? lastQuestion;
    for (var i = msgs.length - 1; i >= 0; i--) {
      if (msgs[i].role == ChatRole.user) {
        lastQuestion = msgs[i].text;
        break;
      }
    }
    if (lastQuestion == null) return;
    // Drop the trailing assistant answer(s) so the new reply replaces them.
    final trimmed = [...msgs];
    while (trimmed.isNotEmpty && trimmed.last.role == ChatRole.assistant) {
      trimmed.removeLast();
    }
    _setCurrentMessages(trimmed);
    await _ask(lastQuestion);
  }
}
