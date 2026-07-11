// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';

/// Calls the `help` Edge Function — an AI that answers HOW-TO questions about the
/// app (navigation, features, "where is X"). It uses no personal data, only the
/// app's knowledge base, and replies in the user's language.
class HelpAiRepository {
  HelpAiRepository(this._client);

  final SupabaseClient _client;

  Future<String> ask(String question) async {
    try {
      final res = await _client.functions
          .invoke('help', body: {'question': question});
      final data = (res.data as Map?)?.cast<String, dynamic>() ?? const {};
      return (data['answer'] as String?)?.trim() ?? '';
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}

final helpAiRepositoryProvider = Provider<HelpAiRepository>(
    (ref) => HelpAiRepository(ref.watch(supabaseClientProvider)));
