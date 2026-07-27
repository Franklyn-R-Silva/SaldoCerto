// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/session/app_context.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/assistant/domain/models/chat_message.dart';
import 'package:saldocerto/features/company/data/company_assistant_repository.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart' show selectedMonthProvider;

/// The company assistant conversation. In-memory UI state, so it re-keys on the
/// account AND the active company (see CLAUDE.md § "Account isolation"): the chat
/// resets to empty whenever either changes, so one company's answers never leak
/// into another's thread on the same device.
final companyAssistantControllerProvider = NotifierProvider<CompanyAssistantController, List<ChatMessage>>(
  CompanyAssistantController.new,
);

class CompanyAssistantController extends Notifier<List<ChatMessage>> {
  bool _sending = false;

  @override
  List<ChatMessage> build() {
    ref.watch(authUserIdProvider);
    ref.watch(activeContextProvider);
    return const [];
  }

  bool get isSending => _sending;

  /// Appends the user's [question], asks the Edge Function, then appends the
  /// reply (or an error line the UI localizes).
  Future<void> send(String question) async {
    final q = question.trim();
    if (q.isEmpty || _sending) return;
    final companyId = ref.read(activeContextProvider).companyId;
    if (companyId == null) return;
    _sending = true;
    state = [...state, ChatMessage(role: ChatRole.user, text: q)];
    try {
      final answer = await ref
          .read(companyAssistantRepositoryProvider)
          .ask(companyId: companyId, question: q, month: ref.read(selectedMonthProvider));
      state = [...state, ChatMessage(role: ChatRole.assistant, text: answer, via: 'keyword')];
    } catch (_) {
      state = [...state, const ChatMessage(role: ChatRole.assistant, text: '', isError: true)];
    } finally {
      _sending = false;
    }
  }
}
