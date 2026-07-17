// Dart imports:
import 'dart:async';
import 'dart:convert';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../../core/logging/app_logger.dart';
import '../../../core/session/user_scoped_prefs.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../data/assistant_conversation_repository.dart';
import '../data/assistant_repository.dart';
import '../domain/chat_message.dart';
import '../domain/conversation.dart';
import '../domain/tx_draft.dart';

/// The assistant's saved conversations, the one currently open, and whether a
/// reply is in flight.
class AssistantState {
  const AssistantState({
    this.conversations = const [],
    this.currentId,
    this.sending = false,
    this.pendingDraft,
  });

  /// Newest first.
  final List<Conversation> conversations;
  final String? currentId;
  final bool sending;

  /// A partial "lançar" draft being filled in over multiple turns. Sent back to
  /// the server so the next answer merges into it. Null when no draft is open.
  final Map<String, dynamic>? pendingDraft;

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
    Map<String, dynamic>? pendingDraft,
    bool clearPendingDraft = false,
  }) =>
      AssistantState(
        conversations: conversations ?? this.conversations,
        currentId: clearCurrent ? null : (currentId ?? this.currentId),
        sending: sending ?? this.sending,
        pendingDraft:
            clearPendingDraft ? null : (pendingDraft ?? this.pendingDraft),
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
    _init();
    return const AssistantState();
  }

  /// Load the local cache first (instant, offline), then merge in the
  /// cross-device history from Supabase (best-effort).
  Future<void> _init() async {
    await _load();
    await _pull();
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

  AssistantConversationRepository get _remote =>
      ref.read(assistantConversationRepositoryProvider);

  /// Merge the cross-device history from Supabase into local state
  /// (last-write-wins per conversation by `updatedAt`). Best-effort: offline or
  /// unconfigured just keeps the local store.
  Future<void> _pull() async {
    final key = _key;
    if (key == null) return;
    try {
      final remote = await _remote.fetchAll();
      if (_key != key || remote.isEmpty) return;
      final byId = {for (final c in state.conversations) c.id: c};
      for (final d in remote) {
        final local = byId[d.id];
        if (local == null || d.updatedAt.isAfter(local.updatedAt)) byId[d.id] = d;
      }
      final merged = byId.values.toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      state = state.copyWith(conversations: merged);
      await _persist();
    } catch (_) {
      // Best-effort — the local store already covers offline.
    }
  }

  Future<void> _safePush(Conversation c) async {
    try {
      await _remote.upsert(c);
    } catch (_) {}
  }

  Future<void> _safeDelete(String id) async {
    try {
      await _remote.delete(id);
    } catch (_) {}
  }

  /// Best-effort upsert of the conversation [id] to Supabase (cross-device).
  void _pushById(String? id) {
    if (id == null || _key == null) return;
    for (final c in state.conversations) {
      if (c.id == id) {
        unawaited(_safePush(c));
        return;
      }
    }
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
  void newConversation() =>
      state = state.copyWith(clearCurrent: true, clearPendingDraft: true);

  String _draftSummary(TxDraft d) =>
      'Lançamento: ${d.description} · ${Formatters.money(d.amount ?? 0)}';

  /// Replace the message at [index] of the open conversation in place (no
  /// reorder), used to flip a draft card to confirmed/cancelled.
  void _updateMessageAt(int index, ChatMessage msg) {
    final id = state.currentId;
    if (id == null) return;
    final convs = [...state.conversations];
    final ci = convs.indexWhere((c) => c.id == id);
    if (ci < 0) return;
    final msgs = [...convs[ci].messages];
    if (index < 0 || index >= msgs.length) return;
    msgs[index] = msg;
    convs[ci] = convs[ci].copyWith(messages: msgs);
    state = state.copyWith(conversations: convs);
  }

  /// Insert the draft at [index] as a real transaction (client-side, under RLS,
  /// reusing the normal creation path incl. card competence), then mark the card
  /// confirmed. Guards against double-taps: only a `pending`/`error` card acts.
  Future<void> confirmDraft(int index) async {
    final id = state.currentId;
    if (id == null) return;
    final msgs = state.messages;
    if (index < 0 || index >= msgs.length) return;
    final m = msgs[index];
    final d = m.draft;
    if (d == null || (m.draftStatus != 'pending' && m.draftStatus != 'error')) {
      return;
    }
    // Mirror TxDraft.isComplete: a blank description must never be persisted.
    if (d.amount == null ||
        d.amount! <= 0 ||
        d.date == null ||
        d.description.trim().isEmpty) {
      return;
    }
    try {
      await ref.read(transactionsControllerProvider.notifier).add(
            categoryId: d.txType == TxType.expense ? d.categoryId : null,
            amount: d.amount!,
            description: d.description,
            occurredOn: d.date!,
            type: d.txType,
            accountId: d.accountId,
          );
      _updateMessageAt(index, m.copyWith(draftStatus: 'confirmed'));
    } catch (e, st) {
      log.e('Assistant confirmDraft failed', error: e, stackTrace: st);
      _updateMessageAt(index, m.copyWith(draftStatus: 'error'));
    }
    await _persist();
    _pushById(id);
  }

  /// Discard the draft card at [index].
  Future<void> cancelDraft(int index) async {
    final msgs = state.messages;
    if (index < 0 || index >= msgs.length) return;
    final m = msgs[index];
    if (m.draft == null || m.draftStatus == 'confirmed') return;
    _updateMessageAt(index, m.copyWith(draftStatus: 'cancelled'));
    await _persist();
  }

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
    unawaited(_safeDelete(id));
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
    _pushById(id);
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
    _pushById(id);
  }

  /// Calls the assistant for [q] and appends its reply to the open conversation.
  Future<void> _ask(String q) async {
    state = state.copyWith(sending: true);
    try {
      // Recent turns (minus the just-added question) give the assistant context
      // so follow-ups like "e no mês passado?" resolve.
      final prior = state.messages.length > 1
          ? state.messages.sublist(0, state.messages.length - 1)
          : const <ChatMessage>[];
      final history = [
        for (final m in prior)
          if (m.text.trim().isNotEmpty && !m.isError)
            {
              'role': m.role == ChatRole.user ? 'user' : 'assistant',
              'content': m.text,
            },
      ];
      final trimmed =
          history.length > 6 ? history.sublist(history.length - 6) : history;
      final reply = await ref
          .read(assistantRepositoryProvider)
          .ask(q, history: trimmed, draft: state.pendingDraft);

      if (reply.isLancar && reply.ready && reply.draft != null) {
        // Complete draft → show the confirmation card; clear the pending draft.
        final d = reply.draft!;
        _setCurrentMessages([
          ...state.messages,
          ChatMessage(
            role: ChatRole.assistant,
            text: _draftSummary(d),
            via: reply.via,
            draft: d,
            draftStatus: 'pending',
          ),
        ]);
        state = state.copyWith(clearPendingDraft: true);
      } else if (reply.isLancar) {
        // Still filling in → show the question, keep the partial draft.
        final ask = reply.answer.trim();
        _setCurrentMessages([
          ...state.messages,
          ChatMessage(
            role: ChatRole.assistant,
            text: ask,
            isError: ask.isEmpty,
            via: reply.via,
          ),
        ]);
        state = reply.draft != null
            ? state.copyWith(pendingDraft: reply.draft!.toMap())
            : state.copyWith(clearPendingDraft: true);
      } else {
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
        state = state.copyWith(clearPendingDraft: true);
      }
    } catch (e, st) {
      // Surface the failure to logs (A10): the user still sees a friendly error
      // bubble, but a swallowed Edge Function error left nothing to debug with.
      log.e('Assistant ask failed', error: e, stackTrace: st);
      _setCurrentMessages([
        ...state.messages,
        const ChatMessage(role: ChatRole.assistant, text: '', isError: true),
      ]);
    }
    state = state.copyWith(sending: false);
    await _persist();
    _pushById(state.currentId);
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
