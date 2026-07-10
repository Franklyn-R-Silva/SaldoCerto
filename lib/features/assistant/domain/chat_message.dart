/// Who authored a chat line: [user] is what the person typed; [assistant] is the
/// reply from the `ask` Edge Function (the MSLR orchestrator).
enum ChatRole { user, assistant }

/// A single line in the "Pergunte ao SaldoCerto" conversation.
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    this.isError = false,
  });

  final ChatRole role;
  final String text;

  /// True when this assistant line stands for a failed request, so the UI can
  /// render a localized error/retry instead of empty text.
  final bool isError;
}

/// The parsed reply from the `ask` Edge Function. The function computes every
/// number server-side (under RLS) and returns the already-formatted [answer];
/// [intent] is the classified intent (for debugging/telemetry), may be null.
class AssistantReply {
  const AssistantReply({required this.answer, this.intent});

  final String answer;
  final String? intent;

  factory AssistantReply.fromMap(Map<String, dynamic> map) => AssistantReply(
        answer: (map['answer'] as String?)?.trim() ?? '',
        intent: map['intent'] as String?,
      );
}
