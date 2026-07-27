// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/assistant/domain/models/conversation.dart';

final assistantConversationRepositoryProvider = Provider<AssistantConversationRepository>(
  (ref) => AssistantConversationRepository(ref.watch(supabaseClientProvider)),
);

/// Syncs the assistant conversation history to Supabase (table
/// `assistant_conversations`, migration 0025) so it follows the account across
/// devices. Online-only: the local SharedPreferences store handles offline; this
/// is the cross-device layer. Errors are mapped to [Failure] and the controller
/// treats sync as best-effort.
class AssistantConversationRepository {
  AssistantConversationRepository(this._client);

  final SupabaseClient _client;

  String get _uid => requireUserId(_client);

  Future<List<Conversation>> fetchAll() async {
    try {
      final rows = await _client
          .from('assistant_conversations')
          .select()
          .eq('user_id', _uid)
          .order('updated_at', ascending: false);
      return rows.map((r) {
        return Conversation.fromJson({
          'id': r['id'],
          'title': r['title'],
          'updatedAt': r['updated_at'],
          'messages': r['messages'] ?? const <dynamic>[],
        });
      }).toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> upsert(Conversation c) async {
    try {
      await _client.from('assistant_conversations').upsert({
        'id': c.id,
        'user_id': _uid,
        'title': c.title,
        'messages': c.messages.map((m) => m.toJson()).toList(),
        'updated_at': c.updatedAt.toIso8601String(),
      });
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('assistant_conversations').delete().eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}
