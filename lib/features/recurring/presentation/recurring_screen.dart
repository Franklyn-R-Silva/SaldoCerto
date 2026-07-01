// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/app_drawer.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/domain/category_icons.dart';
import '../../budget/presentation/categories_controller.dart';
import '../domain/recurring_bill.dart';
import 'recurring_controller.dart';
import 'recurring_form_sheet.dart';

class RecurringScreen extends ConsumerWidget {
  const RecurringScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billsAsync = ref.watch(recurringControllerProvider);
    final total = ref.watch(monthlyBillsTotalProvider);
    final lookup = ref.watch(categoryLookupProvider);

    return Scaffold(
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const Text('Contas fixas'),
        actions: [
          IconButton(
            tooltip: 'Nova conta',
            icon: const Icon(Icons.add),
            onPressed: () => showRecurringFormSheet(context),
          ),
        ],
      ),
      body: billsAsync.when(
        loading: () => const LoadingView(),
        error: (e, _) => ErrorView(
          message: mapError(e).message,
          onRetry: () => ref.invalidate(recurringControllerProvider),
        ),
        data: (bills) {
          if (bills.isEmpty) {
            return EmptyView(
              icon: Icons.event_repeat_outlined,
              message: 'Nenhuma conta fixa cadastrada.\n'
                  'Adicione aluguel, assinaturas e outras contas mensais.',
              action: FilledButton.icon(
                onPressed: () => showRecurringFormSheet(context),
                icon: const Icon(Icons.add),
                label: const Text('Nova conta'),
              ),
            );
          }
          return Column(
            children: [
              _TotalHeader(total: total),
              const Divider(height: 1),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  itemCount: bills.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.xs),
                  itemBuilder: (context, i) {
                    final bill = bills[i];
                    return _BillTile(
                      bill: bill,
                      iconKey: bill.categoryId == null
                          ? 'bills'
                          : lookup[bill.categoryId]?.iconKey ?? 'bills',
                      color: bill.categoryId == null
                          ? null
                          : lookup[bill.categoryId]?.colorValue,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _TotalHeader extends StatelessWidget {
  const _TotalHeader({required this.total});
  final double total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('Total mensal (ativas)',
              style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant)),
          Text(Formatters.money(total),
              style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700, color: AppColors.expense)),
        ],
      ),
    );
  }
}

class _BillTile extends ConsumerWidget {
  const _BillTile({
    required this.bill,
    required this.iconKey,
    required this.color,
  });

  final RecurringBill bill;
  final String iconKey;
  final int? color;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final tint = color != null ? Color(color!) : theme.colorScheme.primary;
    return Card(
      child: ListTile(
        onTap: () => showRecurringFormSheet(context, existing: bill),
        onLongPress: () => _confirmDelete(context, ref),
        leading: CircleAvatar(
          backgroundColor: tint.withValues(alpha: 0.15),
          child: Icon(CategoryIcons.resolve(iconKey), color: tint),
        ),
        title: Text(bill.name,
            style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text('Vence dia ${bill.dueDay}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(Formatters.money(bill.amount),
                style: theme.textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w600)),
            Switch(
              value: bill.active,
              onChanged: (_) async {
                try {
                  await ref
                      .read(recurringControllerProvider.notifier)
                      .toggleActive(bill);
                } catch (e) {
                  if (context.mounted) {
                    showErrorSnackBar(context, mapError(e).message);
                  }
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir conta'),
        content: Text('Excluir "${bill.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Excluir')),
        ],
      ),
    );
    if (ok != true) return;
    try {
      await ref.read(recurringControllerProvider.notifier).remove(bill.id);
    } catch (e) {
      if (context.mounted) showErrorSnackBar(context, mapError(e).message);
    }
  }
}
