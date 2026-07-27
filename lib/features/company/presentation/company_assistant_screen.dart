// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../assistant/domain/chat_message.dart';
import 'company_assistant_controller.dart';

/// "Assistente da empresa" — a chat over the deterministic `ask-company` Edge
/// Function, reusing the personal assistant's [ChatMessage] model and the same
/// bubble styling, but scoped to the active company's books. Pushed from the
/// company drawer, so it owns its own Scaffold.
class CompanyAssistantScreen extends ConsumerStatefulWidget {
  const CompanyAssistantScreen({super.key});

  @override
  ConsumerState<CompanyAssistantScreen> createState() =>
      _CompanyAssistantScreenState();
}

class _CompanyAssistantScreenState
    extends ConsumerState<CompanyAssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    _input.clear();
    // Fire-and-forget: the controller drives the list; scroll after it settles.
    unawaited(
      ref.read(companyAssistantControllerProvider.notifier).send(q).then((_) {
        if (!mounted || !_scroll.hasClients) return;
        _scroll.animateTo(
          _scroll.position.maxScrollExtent + 120,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }),
    );
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final messages = ref.watch(companyAssistantControllerProvider);
    final sending =
        ref.watch(companyAssistantControllerProvider.notifier).isSending;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.companyAssistant)),
      body: Column(
        children: [
          Expanded(
            child: messages.isEmpty
                ? _EmptyState(onPick: _send)
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: messages.length,
                    itemBuilder: (context, i) => _Bubble(message: messages[i]),
                  ),
          ),
          if (sending)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: AppSpacing.xs),
              child: LinearProgressIndicator(),
            ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.md, AppSpacing.xs, AppSpacing.md, AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      onSubmitted: _send,
                      decoration: InputDecoration(
                        hintText: l10n.companyAssistantHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton.filled(
                    onPressed: sending ? null : () => _send(_input.text),
                    icon: const Icon(Icons.send_rounded),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The empty conversation view with a few tappable starter questions.
class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.onPick});

  final void Function(String) onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final suggestions = [
      l10n.companyAssistantQ1,
      l10n.companyAssistantQ2,
      l10n.companyAssistantQ3,
      l10n.companyAssistantQ4,
    ];
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.smart_toy_rounded, size: 48, color: scheme.primary),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.companyAssistantEmpty,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              alignment: WrapAlignment.center,
              children: [
                for (final s in suggestions)
                  ActionChip(label: Text(s), onPressed: () => onPick(s)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A single chat bubble; user lines align right, assistant lines left. An error
/// line renders a localized retry-style message instead of empty text.
class _Bubble extends StatelessWidget {
  const _Bubble({required this.message});

  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.role == ChatRole.user;
    final text = message.isError ? l10n.companyAssistantError : message.text;
    final bg = isUser
        ? scheme.primaryContainer
        : (message.isError
            ? AppColors.expense.withValues(alpha: 0.12)
            : scheme.surfaceContainerHighest);
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        constraints:
            BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadii.md),
        ),
        child: Text(text),
      ),
    );
  }
}
