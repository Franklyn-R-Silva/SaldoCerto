// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

/// The AI's reply: the textual [answer] plus an optional [screen] id the app
/// knows how to open (see `help_navigation.dart`). [screen] is null when the
/// answer doesn't point at a specific screen.
typedef HelpAnswer = ({String answer, String? screen});

/// Calls the `help` Edge Function — an AI that answers HOW-TO questions about the
/// app (navigation, features, "where is X"). It uses no personal data, only the
/// app's knowledge base, and replies in the user's language.
class HelpAiRepository {
  HelpAiRepository(this._client);

  final SupabaseClient _client;

  Future<HelpAnswer> ask(String question) async {
    try {
      final res = await _client.functions.invoke('help', body: {'question': question});
      final data = (res.data as Map?)?.cast<String, dynamic>() ?? const {};
      final screen = (data['screen'] as String?)?.trim();
      return (
        answer: (data['answer'] as String?)?.trim() ?? '',
        screen: (screen == null || screen.isEmpty) ? null : screen,
      );
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}

final helpAiRepositoryProvider = Provider<HelpAiRepository>(
  (ref) => HelpAiRepository(ref.watch(supabaseClientProvider)),
);
