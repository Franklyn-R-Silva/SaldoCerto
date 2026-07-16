// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:saldocerto/l10n/app_localizations.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/privacy/privacy_provider.dart';
import '../../../core/widgets/animations/animated_number.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/list_skeleton.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../domain/transaction.dart';
import '../domain/tx_template.dart';
import 'add_transaction_sheet.dart';
import 'transactions_controller.dart';
import 'transactions_view_prefs.dart';
import 'tx_templates_provider.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    // Seed from the provider so the field and the active filter stay in sync
    // when returning to this screen. The controller is pure UI state; the
    // search/filter *values* and the filtering logic live in providers.
    _searchController =
        TextEditingController(text: ref.read(transactionSearchProvider));
    _searchController.addListener(() {
      ref.read(transactionSearchProvider.notifier).set(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _setFilter(TxType? type) =>
      ref.read(transactionFilterTypeProvider.notifier).set(type);

  void _setTag(String? tag) =>
      ref.read(transactionFilterTagProvider.notifier).set(tag);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final txsAsync = ref.watch(transactionsControllerProvider);
    final filteredTxs = ref.watch(filteredTransactionsProvider);
    final searchQuery = ref.watch(transactionSearchProvider);
    final filterType = ref.watch(transactionFilterTypeProvider);
    final filterTag = ref.watch(transactionFilterTagProvider);
    final hideTags = ref.watch(txHideTagsProvider);
    final expanded = !hideTags; // mutually exclusive: one is always active
    final monthTags = ref.watch(monthTagsProvider);
    final lookup = ref.watch(categoryLookupProvider);
    final accounts = ref.watch(accountLookupProvider);

    // Show the month's tags, plus the active tag if it is no longer present
    // (e.g. after switching month) so the user can always clear it.
    final tagChips = <String>[
      ...monthTags,
      if (filterTag != null && !monthTags.contains(filterTag)) filterTag,
    ];

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: MonthSwitcher(),
        ),
        const Divider(height: 1),
        const _FavoritesStrip(),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: l10n.txSearchHint,
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    suffixIcon: searchQuery.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear_rounded, size: 18),
                            tooltip: l10n.txClearSearch,
                            onPressed: () => _searchController.clear(),
                          )
                        : null,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                        vertical: AppSpacing.sm, horizontal: AppSpacing.md),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                      borderSide: BorderSide(
                          color: Theme.of(context)
                              .colorScheme
                              .outlineVariant
                              .withValues(alpha: 0.5)),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              // Compact filter + view options on the same line as the search:
              // type filter (all/expenses/incomes), hide tags, full text.
              PopupMenuButton<String>(
                tooltip: l10n.txFilterMenuTooltip,
                icon: Icon(
                  Icons.tune_rounded,
                  color: filterType != null
                      ? Theme.of(context).colorScheme.primary
                      : null,
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadii.md)),
                onSelected: (value) {
                  switch (value) {
                    case 'all':
                      _setFilter(null);
                    case 'expense':
                      _setFilter(TxType.expense);
                    case 'income':
                      _setFilter(TxType.income);
                    case 'fulltext':
                      ref.read(txHideTagsProvider.notifier).set(false);
                    case 'hidetags':
                      ref.read(txHideTagsProvider.notifier).set(true);
                      _setTag(null); // a hidden tag filter would trap the user
                  }
                },
                itemBuilder: (_) => [
                  CheckedPopupMenuItem(
                      value: 'all',
                      checked: filterType == null,
                      child: Text(l10n.txFilterAll)),
                  CheckedPopupMenuItem(
                      value: 'expense',
                      checked: filterType == TxType.expense,
                      child: Text(l10n.txFilterExpenses)),
                  CheckedPopupMenuItem(
                      value: 'income',
                      checked: filterType == TxType.income,
                      child: Text(l10n.txFilterIncomes)),
                  const PopupMenuDivider(),
                  // Mutually exclusive display mode (radio): exactly one active.
                  CheckedPopupMenuItem(
                      value: 'fulltext',
                      checked: expanded,
                      child: Text(l10n.txExpandText)),
                  CheckedPopupMenuItem(
                      value: 'hidetags',
                      checked: hideTags,
                      child: Text(l10n.txHideTags)),
                ],
              ),
            ],
          ),
        ),
        if (tagChips.isNotEmpty && !hideTags)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
            child: Row(
              children: [
                AnimatedPressCard(
                  onTap: () => _setTag(null),
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  child: ChoiceChip(
                    avatar: const Icon(Icons.label_outline_rounded, size: 16),
                    label: Text(l10n.txTagFilterAll),
                    selected: filterTag == null,
                    onSelected: (selected) {
                      if (selected) _setTag(null);
                    },
                  ),
                ),
                for (final tag in tagChips) ...[
                  const SizedBox(width: AppSpacing.sm),
                  AnimatedPressCard(
                    onTap: () => _setTag(filterTag == tag ? null : tag),
                    borderRadius: BorderRadius.circular(AppRadii.xl),
                    child: ChoiceChip(
                      label: Text('#$tag'),
                      selected: filterTag == tag,
                      selectedColor:
                          Theme.of(context).colorScheme.secondaryContainer,
                      onSelected: (selected) => _setTag(selected ? tag : null),
                    ),
                  ),
                ],
              ],
            ),
          ),
        const Divider(height: 1),
        Expanded(
          child: AsyncValueView(
            value: txsAsync,
            onRetry: () => ref.invalidate(transactionsControllerProvider),
            loading: const ListSkeleton(),
            data: (txs) {
              if (txs.isEmpty) {
                return EmptyView(
                  icon: Icons.receipt_long_outlined,
                  message: l10n.txEmptyMonth,
                );
              }

              if (filteredTxs.isEmpty) {
                return EmptyView(
                  icon: Icons.search_off_outlined,
                  message: l10n.txEmptyFiltered,
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
                itemCount: filteredTxs.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: AppSpacing.sm),
                itemBuilder: (context, i) => StaggeredItem(
                  index: i,
                  child: _TxTile(
                    tx: filteredTxs[i],
                    category: lookup[filteredTxs[i].categoryId],
                    account: accounts[filteredTxs[i].accountId],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

/// Horizontal strip of quick-entry favorites. Tap logs the entry now (with an
/// Undo); long-press removes the favorite. Hidden when there are none.
class _FavoritesStrip extends ConsumerWidget {
  const _FavoritesStrip();

  Future<void> _quickAdd(
      BuildContext context, WidgetRef ref, TxTemplate t) async {
    final l10n = AppLocalizations.of(context);
    // No saved amount → open the pre-filled sheet instead of logging a zero.
    if (t.amount <= 0) {
      await showAddTransactionSheet(context, template: t);
      return;
    }
    try {
      final id = await ref.read(transactionsControllerProvider.notifier).add(
            categoryId: t.type == TxType.expense ? t.categoryId : null,
            amount: t.amount,
            description: t.description,
            occurredOn: DateTime.now(),
            type: t.type,
            accountId: t.accountId,
            tags: t.tags,
          );
      if (!context.mounted) return;
      showSuccessSnackBar(
        context,
        l10n.quickAddLogged(t.label),
        action: SnackBarAction(
          label: l10n.commonUndo,
          onPressed: () =>
              ref.read(transactionsControllerProvider.notifier).remove(id),
        ),
      );
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
    }
  }

  Future<void> _confirmRemove(
      BuildContext context, WidgetRef ref, TxTemplate t) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
        title: Text(l10n.quickAddRemoveTitle),
        content: Text(l10n.quickAddRemoveBody(t.label)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.commonCancel)),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete),
          ),
        ],
      ),
    );
    if (ok == true) await ref.read(txTemplatesProvider.notifier).remove(t.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final templates = ref.watch(txTemplatesProvider);
    if (templates.isEmpty) return const SizedBox.shrink();
    final lookup = ref.watch(categoryLookupProvider);
    final theme = Theme.of(context);

    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.md, AppSpacing.sm, AppSpacing.md, AppSpacing.sm),
        itemCount: templates.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, i) {
          final t = templates[i];
          final isExpense = t.type == TxType.expense;
          final color = isExpense ? AppColors.expense : AppColors.income;
          final cat = t.categoryId != null ? lookup[t.categoryId] : null;
          final icon = cat != null
              ? CategoryIcons.resolve(cat.iconKey)
              : (isExpense
                  ? Icons.south_west_rounded
                  : Icons.north_east_rounded);
          return Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(AppRadii.xl),
              onTap: () => _quickAdd(context, ref, t),
              onLongPress: () => _confirmRemove(context, ref, t),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md, vertical: 8),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(AppRadii.xl),
                  border: Border.all(color: color.withValues(alpha: 0.30)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(icon, size: 16, color: color),
                    const SizedBox(width: 6),
                    Text(t.label,
                        style: theme.textTheme.labelLarge
                            ?.copyWith(fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TxTile extends ConsumerWidget {
  const _TxTile({required this.tx, required this.category, this.account});
  final Tx tx;
  final Category? category;
  final Account? account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final isPrivate = ref.watch(privacyProvider);
    final hideTags = ref.watch(txHideTagsProvider);
    final expanded = !hideTags;
    final isExpense = tx.type == TxType.expense;
    final color = isExpense ? AppColors.expense : AppColors.income;
    final iconColor =
        category != null ? Color(category!.colorValue) : color;
    final subtitle = [
      category?.name ?? (isExpense ? l10n.txNoCategory : l10n.txIncomeLabel),
      Formatters.date(tx.occurredOn),
      if (account != null) account!.name,
      if (tx.installmentLabel != null)
        l10n.txInstallmentLabel(tx.installmentLabel!),
    ].join(' • ');

    var deleteAll = false;

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        if (tx.isTransfer) {
          return _confirmTransferDelete(context);
        }
        if (tx.isInstallment && tx.installmentGroup != null) {
          final choice = await _confirmInstallmentDelete(context);
          if (choice == null) return false;
          deleteAll = choice == _DeleteChoice.all;
          return true;
        }
        return _confirmDelete(context);
      },
      onDismissed: (_) async {
        try {
          final controller =
              ref.read(transactionsControllerProvider.notifier);
          if (tx.isTransfer) {
            await controller.removeTransferGroup(tx.transferGroup!);
          } else if (deleteAll && tx.installmentGroup != null) {
            await controller.removeGroup(tx.installmentGroup!);
          } else {
            await controller.remove(tx.id);
          }
        } catch (e) {
          if (context.mounted) showErrorSnackBar(context, localizeError(context, e));
        }
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(AppRadii.lg),
        ),
        child: Icon(Icons.delete_outline_rounded,
            color: theme.colorScheme.onErrorContainer),
      ),
      child: AnimatedPressCard(
        onTap: () => showAddTransactionSheet(context, existing: tx),
        borderRadius: BorderRadius.circular(AppRadii.lg),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.lg)),
          child: Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: iconColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppRadii.sm),
                  ),
                  child: Icon(
                    category != null
                        ? CategoryIcons.resolve(category!.iconKey)
                        : (isExpense
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded),
                    color: iconColor,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        tx.description.isEmpty
                            ? subtitle.split(' • ').first
                            : tx.description,
                        maxLines: expanded ? null : 1,
                        overflow: expanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: expanded ? null : 1,
                        overflow: expanded
                            ? TextOverflow.visible
                            : TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (tx.tags.isNotEmpty && !hideTags) ...[
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          children: [
                            for (final tag in tx.tags)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 8, vertical: 2),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.secondaryContainer,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  '#$tag',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color:
                                        theme.colorScheme.onSecondaryContainer,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AnimatedSwitcher(
                  duration: AppMotion.base,
                  child: isPrivate
                      ? Text(
                          Formatters.masked(),
                          key: ValueKey('hidden_tx_${tx.id}'),
                          semanticsLabel: l10n.txHiddenValue,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w800,
                          ),
                        )
                      : AnimatedNumber(
                          key: ValueKey('visible_tx_${tx.id}'),
                          value: tx.amount,
                          formatter: (v) =>
                              '${isExpense ? '-' : '+'} ${Formatters.money(v)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: color,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Future<bool> _confirmDelete(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
      title: Text(l10n.txDeleteTitle),
      content: Text(l10n.txDeleteBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.commonDelete)),
      ],
    ),
  );
  return ok ?? false;
}

Future<bool> _confirmTransferDelete(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
      title: Text(l10n.txTransferDeleteTitle),
      content: Text(l10n.txTransferDeleteBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.commonCancel)),
        FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.txDeleteBoth)),
      ],
    ),
  );
  return ok ?? false;
}

enum _DeleteChoice { one, all }

Future<_DeleteChoice?> _confirmInstallmentDelete(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  return showDialog<_DeleteChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppRadii.xl)),
      title: Text(l10n.txInstallmentDeleteTitle),
      content: Text(l10n.txInstallmentDeleteBody),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.commonCancel)),
        TextButton(
            onPressed: () => Navigator.pop(ctx, _DeleteChoice.one),
            child: Text(l10n.txDeleteOnlyThis)),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, _DeleteChoice.all),
            child: Text(l10n.txDeleteAll)),
      ],
    ),
  );
}
