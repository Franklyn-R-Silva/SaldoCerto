// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/money_field.dart';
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
  final _searchController = TextEditingController();
  String _searchQuery = '';
  TxType? _filterType;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final txsAsync = ref.watch(transactionsControllerProvider);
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
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md, AppSpacing.sm),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Buscar por descrição ou categoria...',
              prefixIcon: const Icon(Icons.search, size: 20),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () => _searchController.clear(),
                    )
                  : null,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.md),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.5)),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
          child: Row(
            children: [
              ChoiceChip(
                label: const Text('Todos'),
                selected: _filterType == null,
                onSelected: (selected) {
                  if (selected) setState(() => _filterType = null);
                },
              ),
              const SizedBox(width: AppSpacing.xs),
              ChoiceChip(
                label: const Text('Despesas'),
                selected: _filterType == TxType.expense,
                selectedColor: AppColors.expense.withValues(alpha: 0.15),
                labelStyle: TextStyle(
                  color: _filterType == TxType.expense ? AppColors.expense : null,
                  fontWeight: _filterType == TxType.expense ? FontWeight.bold : null,
                ),
                onSelected: (selected) {
                  if (selected) setState(() => _filterType = TxType.expense);
                },
              ),
              const SizedBox(width: AppSpacing.xs),
              ChoiceChip(
                label: const Text('Receitas'),
                selected: _filterType == TxType.income,
                selectedColor: AppColors.income.withValues(alpha: 0.15),
                labelStyle: TextStyle(
                  color: _filterType == TxType.income ? AppColors.income : null,
                  fontWeight: _filterType == TxType.income ? FontWeight.bold : null,
                ),
                onSelected: (selected) {
                  if (selected) setState(() => _filterType = TxType.income);
                },
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: txsAsync.when(
            loading: () => const LoadingView(),
            error: (e, _) => ErrorView(
              message: mapError(e).message,
              onRetry: () => ref.invalidate(transactionsControllerProvider),
            ),
            data: (txs) {
              if (txs.isEmpty) {
                return const EmptyView(
                  icon: Icons.receipt_long_outlined,
                  message: 'Nenhum lançamento neste mês.\n'
                      'Toque em "Lançar" para adicionar.',
                );
              }

              final filteredTxs = txs.where((tx) {
                final matchesSearch = tx.description.toLowerCase().contains(_searchQuery) ||
                    (lookup[tx.categoryId]?.name.toLowerCase().contains(_searchQuery) ?? false);
                final matchesType = _filterType == null || tx.type == _filterType;
                return matchesSearch && matchesType;
              }).toList();

              if (filteredTxs.isEmpty) {
                return const EmptyView(
                  icon: Icons.search_off_outlined,
                  message: 'Nenhum lançamento encontrado para os filtros selecionados.',
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                    AppSpacing.md, AppSpacing.sm, AppSpacing.md, 96),
                itemCount: filteredTxs.length,
                separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.xs),
                itemBuilder: (context, i) => _TxTile(
                  tx: filteredTxs[i],
                  category: lookup[filteredTxs[i].categoryId],
                  account: accounts[filteredTxs[i].accountId],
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

    // Shared between confirmDismiss and onDismissed to know the user's choice
    // for installment purchases (this parcel vs. the whole group).
    var deleteAll = false;

    return Dismissible(
      key: ValueKey(tx.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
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
          if (deleteAll && tx.installmentGroup != null) {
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
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete_outline,
            color: theme.colorScheme.onErrorContainer),
      ),
      child: Card(
        child: ListTile(
          onTap: () => showAddTransactionSheet(context, existing: tx),
          leading: CircleAvatar(
            backgroundColor: iconColor.withValues(alpha: 0.15),
            child: Icon(
              category != null
                  ? CategoryIcons.resolve(category!.iconKey)
                  : (isExpense ? Icons.south_west : Icons.north_east),
              color: iconColor,
            ),
          ),
          title: Text(
            tx.description.isEmpty ? subtitle.split(' • ').first : tx.description,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Text(
            '${isExpense ? '-' : '+'} ${Formatters.money(tx.amount)}',
            style: theme.textTheme.titleMedium
                ?.copyWith(color: color, fontWeight: FontWeight.w600),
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

enum _DeleteChoice { one, all }

/// Asks whether to delete just this parcel or the whole installment purchase.
Future<_DeleteChoice?> _confirmInstallmentDelete(BuildContext context) {
  return showDialog<_DeleteChoice>(
    context: context,
    builder: (ctx) => AlertDialog(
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
