// Dart imports:
import 'dart:async';

// Flutter imports:
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

// Package imports:
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:spring_bottom_sheet/spring_bottom_sheet.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/formatting/formatters.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../../dashboard/presentation/dashboard_providers.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/domain/tx_template.dart';
import '../../transactions/presentation/add_transaction_sheet.dart';
import '../domain/chat_message.dart';
import '../domain/tx_draft.dart';
import 'assistant_controller.dart';

/// "Pergunte ao SaldoCerto" — chat over the MSLR assistant with a per-account
/// conversation history, data-driven suggestions, copy/regenerate actions and a
/// searchable history. The reply/numbers come from the `ask` Edge Function
/// (deterministic, under RLS).
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// Opens the normal add-transaction sheet pre-filled from the draft, so the
  /// user can tweak anything before saving (reuses all the manual validations).
  void _editDraft(TxDraft d) {
    unawaited(showAddTransactionSheet(
      context,
      template: TxTemplate(
        id: 'draft',
        label: d.description,
        type: d.txType,
        amount: d.amount ?? 0,
        description: d.description,
        categoryId: d.categoryId,
        accountId: d.accountId,
      ),
    ));
  }

  void _send(String text) {
    final q = text.trim();
    if (q.isEmpty) return;
    ref.read(assistantControllerProvider.notifier).send(q);
    _input.clear();
    _scrollToEnd();
  }

  void _regenerate() {
    ref.read(assistantControllerProvider.notifier).regenerate();
    _scrollToEnd();
  }

  void _copy(String text) {
    Clipboard.setData(ClipboardData(text: text));
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.assistantCopied), duration: const Duration(seconds: 1)),
    );
  }

  void _scrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scroll.hasClients) {
        _scroll.animateTo(
          _scroll.position.maxScrollExtent,
          duration: AppMotion.base,
          curve: Curves.easeOut,
        );
      }
    });
  }

  /// Suggested questions: core intents + the categories the user spent the MOST
  /// on this month (falls back to category order when there's no spend yet).
  List<String> _suggestions() {
    final l10n = AppLocalizations.of(context);
    final cats = ref.read(categoriesControllerProvider).asData?.value ?? const [];
    final spent = ref.read(spentByCategoryProvider);
    final nameById = {for (final c in cats) c.id: c.name};
    final ranked = spent.entries
        .where((e) => e.value > 0 && nameById[e.key] != null)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final topNames = ranked.take(4).map((e) => nameById[e.key]!).toList();
    final names =
        topNames.isNotEmpty ? topNames : [for (final c in cats.take(4)) c.name];
    // 15 perguntas fixas + as dinâmicas por categoria (gasto e lista). Todas as
    // fixas estão fraseadas com as palavras que o roteador da Edge Function
    // reconhece (saldo/sobrou/maior/previsão/compara…), então caem no intent
    // certo pelo fast-path por keyword — 0 token. Intercaladas por tema para não
    // parecerem repetitivas, com as personalizadas por categoria mais no topo.
    return [
      l10n.assistantSuggestBalance,
      l10n.assistantSuggestTop,
      if (names.isNotEmpty) l10n.assistantSuggestCategory(names[0]),
      l10n.assistantSuggestForecast,
      l10n.assistantSuggestCompare,
      if (names.length > 1) l10n.assistantSuggestCategory(names[1]),
      l10n.assistantSuggestLeftover,
      l10n.assistantSuggestBiggest,
      if (names.isNotEmpty) l10n.assistantSuggestListCategory(names[0]),
      l10n.assistantSuggestForecastMonth,
      l10n.assistantSuggestDiff,
      if (names.length > 2) l10n.assistantSuggestCategory(names[2]),
      l10n.assistantSuggestRemaining,
      l10n.assistantSuggestTop5,
      if (names.length > 1) l10n.assistantSuggestListCategory(names[1]),
      l10n.assistantSuggestPace,
      l10n.assistantSuggestCompareSpend,
      if (names.length > 3) l10n.assistantSuggestCategory(names[3]),
      l10n.assistantSuggestBalanceLeft,
      l10n.assistantSuggestTopCategories,
      l10n.assistantSuggestNegative,
    ];
  }

  void _openHistory() => showSpringBottomSheet<void>(
        context: context,
        backgroundColor: Theme.of(context).colorScheme.surface,
        builder: (_) => const _HistorySheet(),
      );

  void _openSuggestions() {
    final suggestions = _suggestions();
    showSpringBottomSheet<void>(
      context: context,
      backgroundColor: Theme.of(context).colorScheme.surface,
      builder: (_) => _SuggestionsSheet(
        suggestions: suggestions,
        onPick: (q) {
          Navigator.pop(context);
          _send(q);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(assistantControllerProvider);
    ref.listen(assistantControllerProvider, (_, _) => _scrollToEnd());

    final lastIndex = state.messages.length - 1;

    return Scaffold(
      appBar: AppBar(
        title: AutoSizeText(l10n.assistantTitle, maxLines: 1, minFontSize: 14),
        actions: [
          IconButton(
            icon: const Icon(Icons.history_rounded),
            tooltip: l10n.assistantHistory,
            onPressed: _openHistory,
          ),
          IconButton(
            icon: const Icon(Icons.add_comment_outlined),
            tooltip: l10n.assistantNewChat,
            onPressed: () =>
                ref.read(assistantControllerProvider.notifier).newConversation(),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: state.messages.isEmpty
                ? _EmptyState(
                    suggestions: _suggestions(),
                    onExample: _send,
                    onMore: _openSuggestions,
                  )
                : ListView.builder(
                    controller: _scroll,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    itemCount: state.messages.length + (state.sending ? 1 : 0),
                    itemBuilder: (context, i) {
                      if (i >= state.messages.length) return const _ThinkingBubble();
                      final m = state.messages[i];
                      // A "lançar" draft renders as a confirmation card instead
                      // of a plain bubble (only while the card data is present;
                      // after a reload it falls back to the summary bubble).
                      if (m.draft != null) {
                        return _DraftCard(
                          draft: m.draft!,
                          status: m.draftStatus ?? 'pending',
                          onConfirm: () => ref
                              .read(assistantControllerProvider.notifier)
                              .confirmDraft(i),
                          onCancel: () => ref
                              .read(assistantControllerProvider.notifier)
                              .cancelDraft(i),
                          onEdit: () => _editDraft(m.draft!),
                        );
                      }
                      final isLastAssistant =
                          m.role == ChatRole.assistant && i == lastIndex;
                      final canAct = m.role == ChatRole.assistant && !m.isError;
                      return _Bubble(
                        message: m,
                        onCopy: canAct ? () => _copy(m.text) : null,
                        onRegenerate:
                            isLastAssistant && !state.sending ? _regenerate : null,
                        onFeedback: canAct
                            ? (v) => ref
                                .read(assistantControllerProvider.notifier)
                                .setFeedback(i, v)
                            : null,
                      );
                    },
                  ),
          ),
          _InputBar(
            controller: _input,
            sending: state.sending,
            onSend: _send,
            onSuggestions: _openSuggestions,
          ),
        ],
      ),
    );
  }
}

/// Searchable bottom sheet listing saved conversations.
class _HistorySheet extends ConsumerStatefulWidget {
  const _HistorySheet();

  @override
  ConsumerState<_HistorySheet> createState() => _HistorySheetState();
}

class _HistorySheetState extends ConsumerState<_HistorySheet> {
  final _query = TextEditingController();

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<bool> _confirmDelete(AppLocalizations l10n) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.assistantDeleteChat),
        content: Text(l10n.assistantDeleteChatConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx, false),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, true),
            child: Text(l10n.assistantDeleteChat),
          ),
        ],
      ),
    );
    return ok ?? false;
  }

  Future<void> _rename(
      AppLocalizations l10n, AssistantController ctrl, String id, String current) async {
    final field = TextEditingController(text: current);
    final name = await showDialog<String>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Text(l10n.assistantRename),
        content: TextField(
          controller: field,
          autofocus: true,
          decoration: InputDecoration(hintText: l10n.assistantRenameHint),
          onSubmitted: (v) => Navigator.pop(dialogCtx, v),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: Text(l10n.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogCtx, field.text),
            child: Text(l10n.assistantRename),
          ),
        ],
      ),
    );
    field.dispose();
    if (name != null && name.trim().isNotEmpty) await ctrl.rename(id, name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = ref.watch(assistantControllerProvider);
    final ctrl = ref.read(assistantControllerProvider.notifier);
    final q = _query.text.trim().toLowerCase();
    final convs = q.isEmpty
        ? state.conversations
        : state.conversations
            .where((c) => c.title.toLowerCase().contains(q))
            .toList();

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.sm, AppSpacing.sm),
              child: Row(
                children: [
                  Text(l10n.assistantHistory,
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.w800)),
                  const Spacer(),
                  TextButton.icon(
                    icon: const Icon(Icons.add_comment_outlined, size: 18),
                    label: Text(l10n.assistantNewChat),
                    onPressed: () {
                      ctrl.newConversation();
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            ),
            if (state.conversations.length > 3)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: TextField(
                  controller: _query,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search_rounded),
                    hintText: l10n.assistantSearch,
                    isDense: true,
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(24)),
                    ),
                  ),
                ),
              ),
            if (state.conversations.isEmpty)
              Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Text(l10n.assistantHistoryEmpty,
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant)),
              )
            else
              Flexible(
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: convs.length,
                  itemBuilder: (context, i) {
                    final c = convs[i];
                    return ListTile(
                      leading: const Icon(Icons.forum_outlined),
                      title: Text(
                          c.title.isEmpty ? l10n.assistantTitle : c.title,
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      subtitle: Text(Formatters.date(c.updatedAt)),
                      selected: c.id == state.currentId,
                      trailing: PopupMenuButton<String>(
                        itemBuilder: (_) => [
                          PopupMenuItem(
                              value: 'rename',
                              child: Text(l10n.assistantRename)),
                          PopupMenuItem(
                              value: 'delete',
                              child: Text(l10n.assistantDeleteChat)),
                        ],
                        onSelected: (v) async {
                          if (v == 'rename') {
                            await _rename(l10n, ctrl, c.id, c.title);
                          } else if (v == 'delete' && await _confirmDelete(l10n)) {
                            await ctrl.delete(c.id);
                          }
                        },
                      ),
                      onTap: () {
                        ctrl.select(c.id);
                        Navigator.pop(context);
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet of suggested questions (data-driven), tap to ask.
class _SuggestionsSheet extends StatelessWidget {
  const _SuggestionsSheet({required this.suggestions, required this.onPick});

  final List<String> suggestions;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      child: ConstrainedBox(
        // Bound the height so the (now 15+) suggestions scroll instead of
        // overflowing the sheet.
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.6,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(l10n.assistantSuggestions,
                    style: Theme.of(context)
                        .textTheme
                        .titleMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ),
            ),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  for (final s in suggestions)
                    ListTile(
                      leading: const Icon(Icons.lightbulb_outline_rounded),
                      title: Text(s),
                      onTap: () => onPick(s),
                    ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Lightweight Markdown for assistant replies (dependency-free, selectable):
/// **bold**/__bold__, bullet lists (-, *, •) and numbered lists (1.). Strips
/// leading heading hashes. Anything else renders as plain text.
class _AssistantText extends StatelessWidget {
  const _AssistantText(this.text, {required this.color});
  final String text;
  final Color color;

  List<TextSpan> _inline(String s, TextStyle base) {
    s = s.replaceFirst(RegExp(r'^\s*#{1,6}\s*'), '');
    final spans = <TextSpan>[];
    final re = RegExp(r'\*\*(.+?)\*\*|__(.+?)__');
    var i = 0;
    for (final m in re.allMatches(s)) {
      if (m.start > i) spans.add(TextSpan(text: s.substring(i, m.start)));
      spans.add(TextSpan(
        text: m.group(1) ?? m.group(2) ?? '',
        style: base.copyWith(fontWeight: FontWeight.w800),
      ));
      i = m.end;
    }
    if (i < s.length) spans.add(TextSpan(text: s.substring(i)));
    return spans.isEmpty ? [TextSpan(text: s)] : spans;
  }

  @override
  Widget build(BuildContext context) {
    final base = TextStyle(color: color, height: 1.35);
    final rows = <Widget>[];
    for (final raw in text.trim().split('\n')) {
      final line = raw.trimRight();
      if (line.trim().isEmpty) {
        rows.add(const SizedBox(height: 6));
        continue;
      }
      final bullet = RegExp(r'^\s*[-*•]\s+(.*)$').firstMatch(line);
      final numbered = RegExp(r'^\s*(\d+)[.)]\s+(.*)$').firstMatch(line);
      String? prefix;
      var content = line;
      if (bullet != null) {
        prefix = '•  ';
        content = bullet.group(1)!;
      } else if (numbered != null) {
        prefix = '${numbered.group(1)}.  ';
        content = numbered.group(2)!;
      }
      rows.add(Padding(
        padding: EdgeInsets.only(bottom: 2, left: prefix != null ? 2 : 0),
        child: SelectableText.rich(
          TextSpan(style: base, children: [
            if (prefix != null)
              TextSpan(
                  text: prefix,
                  style: base.copyWith(fontWeight: FontWeight.w700)),
            ..._inline(content, base),
          ]),
        ),
      ));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: rows,
    );
  }
}

/// One chat bubble. Assistant replies show a "via …" hint plus copy and (on the
/// latest reply) regenerate actions.
class _Bubble extends StatelessWidget {
  const _Bubble({
    required this.message,
    this.onCopy,
    this.onRegenerate,
    this.onFeedback,
  });

  final ChatMessage message;
  final VoidCallback? onCopy;
  final VoidCallback? onRegenerate;
  final ValueChanged<int>? onFeedback;

  static const _viaLabel = {
    'groq': 'Groq',
    'openrouter': 'OpenRouter',
    'keyword': 'palavra-chave',
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final isUser = message.role == ChatRole.user;

    final Color bg;
    final Color fg;
    if (isUser) {
      bg = scheme.primary;
      fg = scheme.onPrimary;
    } else if (message.isError) {
      bg = scheme.errorContainer;
      fg = scheme.onErrorContainer;
    } else {
      bg = scheme.surfaceContainerHighest;
      fg = scheme.onSurface;
    }
    final text = message.isError ? l10n.assistantError : message.text;
    final via = !isUser && !message.isError ? message.via : null;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Column(
        crossAxisAlignment:
            isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.78,
            ),
            decoration: BoxDecoration(
              color: bg,
              borderRadius: BorderRadius.only(
                topLeft: const Radius.circular(AppRadii.lg),
                topRight: const Radius.circular(AppRadii.lg),
                bottomLeft: Radius.circular(isUser ? 16 : 4),
                bottomRight: Radius.circular(isUser ? 4 : 16),
              ),
            ),
            child: (!isUser && !message.isError)
                ? _AssistantText(text, color: fg)
                : SelectableText(text,
                    style: TextStyle(color: fg, height: 1.3)),
          ),
          if (!isUser && !message.isError)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (via != null)
                  Padding(
                    padding: const EdgeInsets.only(left: 6, right: 4),
                    child: Text('via ${_viaLabel[via] ?? via}',
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: scheme.onSurfaceVariant)),
                  ),
                if (onCopy != null)
                  IconButton(
                    icon: const Icon(Icons.copy_rounded, size: 16),
                    tooltip: l10n.assistantCopy,
                    visualDensity: VisualDensity.compact,
                    color: scheme.onSurfaceVariant,
                    onPressed: onCopy,
                  ),
                if (onFeedback != null) ...[
                  IconButton(
                    icon: Icon(
                        message.feedback == 1
                            ? Icons.thumb_up_rounded
                            : Icons.thumb_up_outlined,
                        size: 16),
                    tooltip: l10n.assistantLike,
                    visualDensity: VisualDensity.compact,
                    color: message.feedback == 1
                        ? scheme.primary
                        : scheme.onSurfaceVariant,
                    onPressed: () => onFeedback!(1),
                  ),
                  IconButton(
                    icon: Icon(
                        message.feedback == -1
                            ? Icons.thumb_down_rounded
                            : Icons.thumb_down_outlined,
                        size: 16),
                    tooltip: l10n.assistantDislike,
                    visualDensity: VisualDensity.compact,
                    color: message.feedback == -1
                        ? scheme.error
                        : scheme.onSurfaceVariant,
                    onPressed: () => onFeedback!(-1),
                  ),
                ],
                if (onRegenerate != null)
                  IconButton(
                    icon: const Icon(Icons.refresh_rounded, size: 16),
                    tooltip: l10n.assistantRegenerate,
                    visualDensity: VisualDensity.compact,
                    color: scheme.onSurfaceVariant,
                    onPressed: onRegenerate,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

/// A left-aligned placeholder shown while the reply is in flight.
class _ThinkingBubble extends StatelessWidget {
  const _ThinkingBubble();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHighest,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppRadii.lg),
            topRight: Radius.circular(AppRadii.lg),
            bottomLeft: Radius.circular(4),
            bottomRight: Radius.circular(AppRadii.lg),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(width: 10),
            Text(l10n.assistantThinking,
                style: TextStyle(color: scheme.onSurfaceVariant)),
          ],
        ),
      ),
    );
  }
}

/// Empty state with data-driven suggestion chips + a "more suggestions" button.
class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.suggestions,
    required this.onExample,
    required this.onMore,
  });

  final List<String> suggestions;
  final ValueChanged<String> onExample;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.forum_outlined, size: 56, color: scheme.primary),
            const SizedBox(height: AppSpacing.md),
            Text(
              l10n.assistantEmptyTitle,
              textAlign: TextAlign.center,
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              l10n.assistantEmptyBody,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final ex in suggestions.take(3))
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: ActionChip(
                  avatar: const Icon(Icons.north_east_rounded, size: 16),
                  label: Text(ex),
                  onPressed: () => onExample(ex),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            TextButton.icon(
              icon: const Icon(Icons.lightbulb_outline_rounded),
              label: Text(l10n.assistantSuggestions),
              onPressed: onMore,
            ),
          ],
        ),
      ),
    );
  }
}

/// Suggestions button + text input + send button, padded for the keyboard.
class _InputBar extends StatelessWidget {
  const _InputBar({
    required this.controller,
    required this.sending,
    required this.onSend,
    required this.onSuggestions,
  });

  final TextEditingController controller;
  final bool sending;
  final ValueChanged<String> onSend;
  final VoidCallback onSuggestions;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;

    return Material(
      elevation: 8,
      color: scheme.surface,
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.sm, AppSpacing.sm,
            AppSpacing.sm + viewInsets),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            IconButton(
              icon: const Icon(Icons.lightbulb_outline_rounded),
              tooltip: l10n.assistantSuggestions,
              onPressed: onSuggestions,
            ),
            Expanded(
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                textInputAction: TextInputAction.send,
                onSubmitted: sending ? null : onSend,
                decoration: InputDecoration(
                  hintText: l10n.assistantInputHint,
                  border: const OutlineInputBorder(
                    borderRadius: BorderRadius.all(Radius.circular(24)),
                  ),
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: l10n.assistantSendTooltip,
              onPressed: sending ? null : () => onSend(controller.text),
              icon: const Icon(Icons.send_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

/// A confirmation card for a transaction the assistant proposed ("lançar por
/// IA"). Nothing is written until the user taps Confirmar; it reuses the normal
/// creation path. Shows confirmed/cancelled states after the choice.
class _DraftCard extends ConsumerWidget {
  const _DraftCard({
    required this.draft,
    required this.status,
    required this.onConfirm,
    required this.onEdit,
    required this.onCancel,
  });

  final TxDraft draft;
  final String status; // pending | confirmed | cancelled | error
  final VoidCallback onConfirm;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final cat = draft.categoryId != null
        ? ref.watch(categoryLookupProvider)[draft.categoryId]
        : null;
    final acc = draft.accountId != null
        ? ref.watch(accountLookupProvider)[draft.accountId]
        : null;
    final isIncome = draft.txType == TxType.income;
    final amountColor = isIncome ? AppColors.income : AppColors.expense;
    final confirmed = status == 'confirmed';
    final cancelled = status == 'cancelled';
    final actionable = status == 'pending' || status == 'error';

    final accentColor = confirmed ? AppColors.income : scheme.primary;

    return Opacity(
      opacity: cancelled ? 0.55 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md, right: 32),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: accentColor.withValues(alpha: 0.35), width: 1.5),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                    confirmed
                        ? Icons.check_circle_rounded
                        : (cancelled
                            ? Icons.cancel_outlined
                            : Icons.receipt_long_rounded),
                    color: accentColor,
                    size: 20),
                const SizedBox(width: AppSpacing.sm),
                Text(
                  confirmed
                      ? l10n.assistantDraftDone
                      : (cancelled
                          ? l10n.assistantDraftCancelled
                          : l10n.assistantDraftTitle),
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: amountColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    isIncome
                        ? l10n.assistantDraftIncome
                        : l10n.assistantDraftExpense,
                    style: TextStyle(
                        color: amountColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12),
                  ),
                ),
              ],
            ),
            const Divider(height: AppSpacing.lg),
            Text(
              Formatters.money(draft.amount ?? 0),
              style: theme.textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800, color: amountColor),
            ),
            const SizedBox(height: AppSpacing.sm),
            _kv(context, l10n.assistantDraftDescription, draft.description),
            _kv(
              context,
              l10n.assistantDraftCategory,
              cat?.name ?? l10n.assistantDraftNoCategory,
              leading: cat != null
                  ? Icon(CategoryIcons.resolve(cat.iconKey),
                      size: 16, color: Color(cat.colorValue))
                  : null,
            ),
            _kv(context, l10n.assistantDraftAccount, acc?.name ?? '—'),
            _kv(context, l10n.assistantDraftDate,
                Formatters.date(draft.date ?? DateTime.now())),
            if (status == 'error') ...[
              const SizedBox(height: AppSpacing.sm),
              Text(l10n.assistantDraftError,
                  style: const TextStyle(color: AppColors.expense, fontSize: 13)),
            ],
            if (actionable) ...[
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: onConfirm,
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(l10n.assistantDraftConfirm),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    tooltip: l10n.assistantDraftEdit,
                    onPressed: onEdit,
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: l10n.assistantDraftCancel,
                    onPressed: onCancel,
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _kv(BuildContext context, String label, String value,
      {Widget? leading}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 84,
            child: Text(label,
                style: theme.textTheme.bodySmall
                    ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          ),
          if (leading != null) ...[leading, const SizedBox(width: 4)],
          Expanded(
            child: Text(value,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
