// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/money_field.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_controller.dart';
import '../domain/transaction.dart';
import 'transactions_controller.dart';

/// Opens the transfer / bill payment sheet.
Future<void> showTransferSheet(
  BuildContext context, {
  Account? initialSourceAccount,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (_) => _TransferForm(initialSource: initialSourceAccount),
  );
}

class _TransferForm extends ConsumerStatefulWidget {
  const _TransferForm({this.initialSource});
  final Account? initialSource;

  @override
  ConsumerState<_TransferForm> createState() => _TransferFormState();
}

class _TransferFormState extends ConsumerState<_TransferForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _description;
  String? _sourceAccountId;
  String? _destAccountId;
  DateTime _date = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController();
    _description = TextEditingController(text: 'Transferência entre contas');
    _sourceAccountId = widget.initialSource?.id;
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _save(List<Account> accounts) async {
    if (!_formKey.currentState!.validate()) return;

    final amount = Formatters.parseAmount(_amount.text);
    if (amount == null || amount <= 0) {
      showErrorSnackBar(context, 'Informe um valor maior que zero.');
      return;
    }
    if (_sourceAccountId == null || _destAccountId == null) {
      showErrorSnackBar(context, 'Selecione a conta de origem e a de destino.');
      return;
    }
    if (_sourceAccountId == _destAccountId) {
      showErrorSnackBar(context, 'A conta de origem e destino devem ser diferentes.');
      return;
    }

    final sourceAcc = accounts.firstWhere((a) => a.id == _sourceAccountId);
    final destAcc = accounts.firstWhere((a) => a.id == _destAccountId);

    setState(() => _saving = true);
    try {
      final controller = ref.read(transactionsControllerProvider.notifier);
      final descText = _description.text.trim();

      // Saída da conta de origem
      await controller.add(
        categoryId: null,
        amount: amount,
        description: '$descText ➔ ${destAcc.name}',
        occurredOn: _date,
        type: TxType.expense,
        accountId: _sourceAccountId,
      );

      // Entrada na conta de destino
      await controller.add(
        categoryId: null,
        amount: amount,
        description: '$descText ⬅ ${sourceAcc.name}',
        occurredOn: _date,
        type: TxType.income,
        accountId: _destAccountId,
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, mapError(e).message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final accounts =
        ref.watch(accountsControllerProvider).asData?.value ?? const <Account>[];
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_sourceAccountId == null && accounts.isNotEmpty) {
      _sourceAccountId = accounts.first.id;
    }
    if (_destAccountId == null && accounts.length > 1) {
      _destAccountId = accounts.firstWhere((a) => a.id != _sourceAccountId, orElse: () => accounts.last).id;
    }

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
          AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.lg + bottomInset),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            StaggeredItem(
              index: 0,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(Icons.sync_alt_rounded, color: scheme.primary),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Transferir / Pagar Fatura',
                            style: theme.textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.w700)),
                        Text('Movimente saldo sem distorcer despesas',
                            style: theme.textTheme.bodySmall?.copyWith(
                                color: scheme.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 1,
              child: DropdownButtonFormField<String?>(
                initialValue: _sourceAccountId,
                decoration: const InputDecoration(
                  labelText: 'Conta de Origem (Sai o valor)',
                  prefixIcon: Icon(Icons.outbound_outlined),
                ),
                items: [
                  for (final a in accounts)
                    DropdownMenuItem(
                      value: a.id,
                      child: Row(
                        children: [
                          Icon(a.type.icon, size: 20, color: Color(a.colorValue)),
                          const SizedBox(width: AppSpacing.sm),
                          Text(a.name),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() {
                  _sourceAccountId = v;
                  if (_destAccountId == v && accounts.length > 1) {
                    _destAccountId = accounts.firstWhere((a) => a.id != v).id;
                  }
                }),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 2,
              child: DropdownButtonFormField<String?>(
                initialValue: _destAccountId,
                decoration: const InputDecoration(
                  labelText: 'Conta de Destino (Entra o valor)',
                  prefixIcon: Icon(Icons.inbox_outlined),
                ),
                items: [
                  for (final a in accounts)
                    DropdownMenuItem(
                      value: a.id,
                      child: Row(
                        children: [
                          Icon(a.type.icon, size: 20, color: Color(a.colorValue)),
                          const SizedBox(width: AppSpacing.sm),
                          Text(a.name),
                        ],
                      ),
                    ),
                ],
                onChanged: (v) => setState(() => _destAccountId = v),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 3,
              child: MoneyField(
                controller: _amount,
                label: 'Valor a transferir (R\$)',
                autofocus: true,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 4,
              child: TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                decoration: const InputDecoration(
                  labelText: 'Descrição ou Motivo',
                  hintText: 'Ex.: Pagamento Fatura Nubank',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 5,
              child: AnimatedPressCard(
                borderRadius: BorderRadius.circular(14),
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: Text('Data: ${Formatters.date(_date)}'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            StaggeredItem(
              index: 6,
              child: AnimatedPressCard(
                onTap: _saving ? null : () => _save(accounts),
                borderRadius: BorderRadius.circular(16),
                child: FilledButton.icon(
                  onPressed: _saving ? null : () => _save(accounts),
                  icon: const Icon(Icons.sync_alt_rounded),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  label: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : const Text('Realizar Transferência',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
