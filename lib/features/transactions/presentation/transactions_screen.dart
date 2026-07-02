// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
import '../../../core/widgets/month_switcher.dart';
import '../../../core/widgets/state_views.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../../budget/domain/category.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../domain/transaction.dart';
import 'add_transaction_sheet.dart';
import 'transactions_controller.dart';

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

  @override
  Widget build(BuildContext context) {
    final txsAsync = ref.watch(transactionsControllerProvider);
    final filteredTxs = ref.watch(filteredTransactionsProvider);
    final searchQuery = ref.watch(transactionSearchProvider);
    final filterType = ref.watch(transactionFilterTypeProvider);
    final lookup = ref.watch(categoryLookupProvider);
    final accounts = ref.watch(accountLookupProvider);

    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
          child: MonthSwitcher(),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar por descrição ou categoria...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear_rounded, size: 18),
                      tooltip: 'Limpar busca',
                      onPressed: () => _searchController.clear(),
                    )
                  : null,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                  vertical: AppSpacing.sm, horizontal: AppSpacing.md),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(
                    color: Theme.of(context)
                        .colorScheme
                        .outlineVariant
                        .withValues(alpha: 0.5)),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(
              AppSpacing.md, 4, AppSpacing.md, AppSpacing.sm),
          child: Row(
            children: [
              AnimatedPressCard(
                onTap: () => _setFilter(null),
                borderRadius: BorderRadius.circular(20),
                child: ChoiceChip(
                  label: const Text('Todos'),
                  selected: filterType == null,
                  onSelected: (selected) {
                    if (selected) _setFilter(null);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () => _setFilter(TxType.expense),
                borderRadius: BorderRadius.circular(20),
                child: ChoiceChip(
                  label: const Text('Despesas'),
                  selected: filterType == TxType.expense,
                  selectedColor: AppColors.expense.withValues(alpha: 0.15),
                  labelStyle: TextStyle(
                    color:
                        filterType == TxType.expense ? AppColors.expense : null,
                    fontWeight:
                        filterType == TxType.expense ? FontWeight.bold : null,
                  ),
                  onSelected: (selected) {
                    if (selected) _setFilter(TxType.expense);
                  },
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              AnimatedPressCard(
                onTap: () => _setFilter(TxType.income),
                borderRadius: BorderRadius.circular(20),
                child: ChoiceChip(
                  label: const Text('Receitas'),
                  selected: filterType == TxType.income,
                  selectedColor: AppColors.income.withValues(alpha: 0.15),
                  labelStyle: TextStyle(
                    color:
                        filterType == TxType.income ? AppColors.income : null,
                    fontWeight:
                        filterType == TxType.income ? FontWeight.bold : null,
                  ),
                  onSelected: (selected) {
                    if (selected) _setFilter(TxType.income);
                  },
                ),
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: AsyncValueView(
            value: txsAsync,
            onRetry: () => ref.invalidate(transactionsControllerProvider),
            data: (txs) {
              if (txs.isEmpty) {
                return const EmptyView(
                  icon: Icons.receipt_long_outlined,
                  message: 'Nenhum lançamento neste mês.\n'
                      'Toque em "Lançar" para adicionar.',
                );
              }

              if (filteredTxs.isEmpty) {
                return const EmptyView(
                  icon: Icons.search_off_outlined,
                  message:
                      'Nenhum lançamento encontrado para os filtros selecionados.',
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

class _TxTile extends ConsumerWidget {
  const _TxTile({required this.tx, required this.category, this.account});
  final Tx tx;
  final Category? category;
  final Account? account;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final isPrivate = ref.watch(privacyProvider);
    final isExpense = tx.type == TxType.expense;
    final color = isExpense ? AppColors.expense : AppColors.income;
    final iconColor =
        category != null ? Color(category!.colorValue) : color;
    final subtitle = [
      category?.name ?? (isExpense ? 'Sem categoria' : 'Receita'),
      Formatters.date(tx.occurredOn),
      if (account != null) account!.name,
      if (tx.installmentLabel != null) 'parcela ${tx.installmentLabel}',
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
          if (context.mounted) showErrorSnackBar(context, mapError(e).message);
        }
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSpacing.lg),
        decoration: BoxDecoration(
          color: theme.colorScheme.errorContainer,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline_rounded,
            color: theme.colorScheme.onErrorContainer),
      ),
      child: AnimatedPressCard(
        onTap: () => showAddTransactionSheet(context, existing: tx),
        borderRadius: BorderRadius.circular(16),
        child: Card(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                    borderRadius: BorderRadius.circular(12),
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
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: isPrivate
                      ? Text(
                          'R\$ •••••',
                          key: ValueKey('hidden_tx_${tx.id}'),
                          semanticsLabel: 'valor oculto',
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
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Excluir lançamento'),
      content: const Text('Deseja excluir este lançamento?'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
        FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir')),
      ],
    ),
  );
  return ok ?? false;
}

Future<bool> _confirmTransferDelete(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Excluir transferência'),
      content: const Text(
          'Este lançamento faz parte de uma transferência. As duas pernas '
          '(saída e entrada) serão excluídas juntas.'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar')),
        FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
              foregroundColor: Theme.of(ctx).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir ambas')),
      ],
    ),
  );
  return ok ?? false;
}

enum _DeleteChoice { one, all }

Future<_DeleteChoice?> _confirmInstallmentDelete(BuildContext context) {
  return showDialog<_DeleteChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Excluir parcela'),
      content: const Text(
          'Este lançamento é parcelado. Excluir só esta parcela ou todas?'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar')),
        TextButton(
            onPressed: () => Navigator.pop(ctx, _DeleteChoice.one),
            child: const Text('Só esta')),
        FilledButton(
            onPressed: () => Navigator.pop(ctx, _DeleteChoice.all),
            child: const Text('Todas')),
      ],
    ),
  );
}
