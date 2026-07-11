/// Who authored a chat line: [user] is what the person typed; [assistant] is the
/// reply from the `ask` Edge Function (the MSLR orchestrator).
enum ChatRole { user, assistant }

/// A single line in the "Pergunte ao SaldoCerto" conversation.
class ChatMessage {
  const ChatMessage({
    required this.role,
    required this.text,
    this.isError = false,
    this.via,
    this.feedback = 0,
  });

  final ChatRole role;
  final String text;

  /// True when this assistant line stands for a failed request, so the UI can
  /// render a localized error/retry instead of empty text.
  final bool isError;

  /// Which router answered this assistant line: `groq` / `openrouter` / `keyword`
  /// (null for user lines or errors). Shown as a small "via …" hint.
  final String? via;

  /// User rating of an assistant reply: `1` 👍, `-1` 👎, `0` none.
  final int feedback;

  ChatMessage copyWith({int? feedback}) => ChatMessage(
        role: role,
        text: text,
        isError: isError,
        via: via,
        feedback: feedback ?? this.feedback,
      );

  Map<String, dynamic> toJson() => {
        'role': role.name,
        'text': text,
        'isError': isError,
        if (via != null) 'via': via,
        if (feedback != 0) 'feedback': feedback,
      };

  factory ChatMessage.fromJson(Map<String, dynamic> m) => ChatMessage(
        role: m['role'] == 'user' ? ChatRole.user : ChatRole.assistant,
        text: (m['text'] as String?) ?? '',
        isError: (m['isError'] as bool?) ?? false,
        via: m['via'] as String?,
        feedback: (m['feedback'] as num?)?.toInt() ?? 0,
      );
}

/// The parsed reply from the `ask` Edge Function. The function computes every
/// number server-side (under RLS) and returns the already-formatted [answer];
/// [intent] is the classified intent and [via] is which free router answered
/// (`groq`/`openrouter`/`keyword`) — both for display/telemetry, may be null.
class AssistantReply {
  const AssistantReply({required this.answer, this.intent, this.via});

  final String answer;
  final String? intent;
  final String? via;

  factory AssistantReply.fromMap(Map<String, dynamic> map) => AssistantReply(
        answer: (map['answer'] as String?)?.trim() ?? '',
        intent: map['intent'] as String?,
        via: map['via'] as String?,
      );
}
