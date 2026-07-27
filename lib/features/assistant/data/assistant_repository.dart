// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/assistant/domain/models/chat_message.dart';

final assistantRepositoryProvider = Provider<AssistantRepository>(
  (ref) => AssistantRepository(ref.watch(supabaseClientProvider)),
);

/// Talks to the `ask` Edge Function (the MSLR orchestrator). All the reasoning
/// and maths happen server-side under RLS; this repo only ships the question and
/// unwraps the reply, mapping low-level errors to a [Failure] like other repos.
class AssistantRepository {
  AssistantRepository(this._client);

  final SupabaseClient _client;

  Future<AssistantReply> ask(
    String question, {
    List<Map<String, String>> history = const [],
    Map<String, dynamic>? draft,
  }) async {
    try {
      final res = await _client.functions.invoke(
        'ask',
        body: {
          'question': question,
          'history': history,
          // A partial "lançar" draft from a prior turn, so the server merges this
          // answer into it (slot-filling) instead of re-routing from scratch.
          'draft': ?draft,
        },
      );
      final data = (res.data as Map?)?.cast<String, dynamic>() ?? const {};
      return AssistantReply.fromMap(data);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}
