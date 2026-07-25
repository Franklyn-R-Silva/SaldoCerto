// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../transactions/domain/transaction.dart' show TxType;
import '../domain/company_tx.dart';
import 'company_home_screen.dart';
import 'company_providers.dart';
import 'mode_switch_button.dart';

/// The company app shell: a distinct home + tabs from the personal shell. Shown
/// by [HomeGate] whenever the active context is a company.
class CompanyShell extends ConsumerStatefulWidget {
  const CompanyShell({super.key});

  @override
  ConsumerState<CompanyShell> createState() => _CompanyShellState();
}

class _CompanyShellState extends ConsumerState<CompanyShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final company = ref.watch(activeCompanyProvider);
    final companiesAsync = ref.watch(myCompaniesProvider);

    // No company resolved yet: distinguish "still loading" from "none created".
    if (company == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Empresa'),
          actions: const [ModeSwitchButton()],
        ),
        body: companiesAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const _NoCompanyView(),
      );
    }

    final titles = ['Início', 'Lançamentos', 'A pagar/receber'];
    return Scaffold(
      appBar: AppBar(
        title: Text(_index == 0 ? company.name : titles[_index],
            style: const TextStyle(fontWeight: FontWeight.w700)),
        actions: const [ModeSwitchButton()],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showCompanyEntrySheet(context),
        child: const Icon(Icons.add_rounded),
      ),
      body: switch (_index) {
        1 => const _EntriesList(),
        2 => const _PendingList(),
        _ => const CompanyHomeScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_rounded), label: 'Início'),
          NavigationDestination(
              icon: Icon(Icons.receipt_long_rounded), label: 'Lançamentos'),
          NavigationDestination(
              icon: Icon(Icons.event_note_rounded), label: 'A pagar'),
        ],
      ),
    );
  }
}

class _NoCompanyView extends ConsumerWidget {
  const _NoCompanyView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.business_center_rounded, size: 48),
            const SizedBox(height: AppSpacing.md),
            Text('Nenhuma empresa ainda',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text('Crie a primeira empresa para começar a controlar o caixa.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () => showCreateCompanySheet(context, ref),
              icon: const Icon(Icons.add_business_rounded),
              label: const Text('Criar empresa'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntriesList extends ConsumerWidget {
  const _EntriesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(companyTransactionsControllerProvider);
    return AsyncValueView<List<CompanyTx>>(
      value: async,
      onRetry: () => ref.invalidate(companyTransactionsControllerProvider),
      data: (txs) {
        if (txs.isEmpty) {
          return const Center(child: Text('Nenhum lançamento neste mês.'));
        }
        return ListView.separated(
          itemCount: txs.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final t = txs[i];
            final color = t.isIncome ? AppColors.income : AppColors.expense;
            return ListTile(
              leading: Icon(
                  t.isIncome
                      ? Icons.south_west_rounded
                      : Icons.north_east_rounded,
                  color: color),
              title: Text(t.description.isEmpty ? '—' : t.description),
              subtitle: Text(Formatters.date(t.occurredOn)),
              trailing: Text(Formatters.money(t.amount),
                  style: TextStyle(color: color, fontWeight: FontWeight.w600)),
              onLongPress: () => ref
                  .read(companyTransactionsControllerProvider.notifier)
                  .remove(t.id),
            );
          },
        );
      },
    );
  }
}

class _PendingList extends ConsumerWidget {
  const _PendingList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(companyPendingProvider);
    return AsyncValueView<List<CompanyTx>>(
      value: async,
      onRetry: () => ref.invalidate(companyPendingProvider),
      data: (txs) {
        if (txs.isEmpty) {
          return const Center(child: Text('Nada pendente. 🎉'));
        }
        return ListView.separated(
          itemCount: txs.length,
          separatorBuilder: (_, _) => const Divider(height: 1),
          itemBuilder: (context, i) {
            final t = txs[i];
            final color = t.isIncome ? AppColors.income : AppColors.expense;
            return ListTile(
              title: Text(t.description.isEmpty ? '—' : t.description),
              subtitle: Text(t.dueDate != null
                  ? 'Vence em ${Formatters.date(t.dueDate!)}'
                  : 'Sem vencimento'),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(Formatters.money(t.amount),
                      style:
                          TextStyle(color: color, fontWeight: FontWeight.w600)),
                  TextButton(
                    onPressed: () => ref
                        .read(companyTransactionsControllerProvider.notifier)
                        .settle(t.id),
                    child: Text(t.isIncome ? 'Recebido' : 'Pago'),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

/// Bottom-sheet form to record a company entry (settled or a pending payable).
Future<void> showCompanyEntrySheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _CompanyEntryForm(),
  );
}

class _CompanyEntryForm extends ConsumerStatefulWidget {
  const _CompanyEntryForm();

  @override
  ConsumerState<_CompanyEntryForm> createState() => _CompanyEntryFormState();
}

class _CompanyEntryFormState extends ConsumerState<_CompanyEntryForm> {
  final _amount = TextEditingController();
  final _desc = TextEditingController();
  TxType _type = TxType.expense;
  bool _pending = false;
  final DateTime _date = DateTime.now();
  DateTime? _due;
  bool _saving = false;

  @override
  void dispose() {
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = Formatters.parseAmount(_amount.text);
    if (amount == null || amount <= 0 || _saving) return;
    setState(() => _saving = true);
    try {
      await ref.read(companyTransactionsControllerProvider.notifier).add(
            amount: amount,
            description: _desc.text.trim(),
            occurredOn: _date,
            type: _type,
            dueDate: _pending ? (_due ?? _date) : null,
            status:
                _pending ? CompanyTxStatus.pending : CompanyTxStatus.settled,
          );
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final viewInsets = MediaQuery.of(context).viewInsets;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md,
          viewInsets.bottom + AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Novo lançamento',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          SegmentedButton<TxType>(
            segments: const [
              ButtonSegment(value: TxType.expense, label: Text('Saída')),
              ButtonSegment(value: TxType.income, label: Text('Entrada')),
            ],
            selected: {_type},
            onSelectionChanged: (s) => setState(() => _type = s.first),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _amount,
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Valor'),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _desc,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Descrição'),
          ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _pending,
            onChanged: (v) => setState(() => _pending = v),
            title: const Text('É conta a pagar/receber (pendente)'),
          ),
          if (_pending)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.event_rounded),
              title: Text(_due == null
                  ? 'Definir vencimento'
                  : 'Vence em ${Formatters.date(_due!)}'),
              onTap: () async {
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _due ?? _date,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                );
                if (picked != null) setState(() => _due = picked);
              },
            ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}
