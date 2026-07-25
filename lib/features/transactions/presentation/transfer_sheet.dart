// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/animations/animated_press_card.dart';
import '../../../core/widgets/animations/staggered_item.dart';
import '../../../core/widgets/info_hint.dart';
import '../../../core/widgets/money_field.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/presentation/accounts_controller.dart';
import 'transactions_controller.dart';

/// Opens the transfer / bill payment sheet. Pass [initialDestAccount] to
/// pre-select the destination (e.g. paying a credit-card invoice into the card).
Future<void> showTransferSheet(
  BuildContext context, {
  Account? initialSourceAccount,
  Account? initialDestAccount,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.sheet)),
    ),
    builder: (_) => _TransferForm(
      initialSource: initialSourceAccount,
      initialDest: initialDestAccount,
    ),
  );
}

class _TransferForm extends ConsumerStatefulWidget {
  const _TransferForm({this.initialSource, this.initialDest});
  final Account? initialSource;
  final Account? initialDest;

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
  bool _descInitialized = false;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController();
    _description = TextEditingController();
    _sourceAccountId = widget.initialSource?.id;
    _destAccountId = widget.initialDest?.id;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_descInitialized) {
      _descInitialized = true;
      _description.text =
          AppLocalizations.of(context).txTransferDefaultDescription;
    }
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
    if (picked != null && mounted) setState(() => _date = picked);
  }

  Future<void> _save(List<Account> accounts) async {
    if (!_formKey.currentState!.validate()) return;

    final l10n = AppLocalizations.of(context);
    final amount = Formatters.parseAmount(_amount.text);
    if (amount == null || amount <= 0) {
      showErrorSnackBar(context, l10n.txAmountPositive);
      return;
    }
    if (_sourceAccountId == null || _destAccountId == null) {
      showErrorSnackBar(context, l10n.txTransferSelectAccounts);
      return;
    }
    if (_sourceAccountId == _destAccountId) {
      showErrorSnackBar(context, l10n.txTransferSameAccount);
      return;
    }

    // Resolve without firstWhere-throwing: an account could have been deleted
    // elsewhere while this sheet is open, leaving a stale selected id.
    Account? sourceAcc;
    Account? destAcc;
    for (final a in accounts) {
      if (a.id == _sourceAccountId) sourceAcc = a;
      if (a.id == _destAccountId) destAcc = a;
    }
    if (sourceAcc == null || destAcc == null) {
      showErrorSnackBar(context, l10n.txTransferSelectAccounts);
      return;
    }

    setState(() => _saving = true);
    try {
      final controller = ref.read(transactionsControllerProvider.notifier);
      final descText = _description.text.trim();

      // As duas pernas são gravadas juntas, vinculadas por um transfer_group,
      // para poderem ser excluídas como par (sem sobrar meia-transferência).
      await controller.addTransfer(
        amount: amount,
        occurredOn: _date,
        sourceAccountId: _sourceAccountId!,
        destAccountId: _destAccountId!,
        sourceDescription: '$descText ➔ ${destAcc.name}',
        destDescription: '$descText ⬅ ${sourceAcc.name}',
      );

      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) showErrorSnackBar(context, localizeError(context, e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final accounts =
        ref.watch(accountsControllerProvider).asData?.value ?? const <Account>[];
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    if (_sourceAccountId == null && accounts.isNotEmpty) {
      // Avoid defaulting the source to the (possibly pre-selected) destination.
      _sourceAccountId = accounts
          .firstWhere((a) => a.id != _destAccountId, orElse: () => accounts.first)
          .id;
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
                      borderRadius: BorderRadius.circular(AppRadii.md),
                    ),
                    child: Icon(Icons.sync_alt_rounded, color: scheme.primary),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(l10n.txTransferTitle,
                                  style: theme.textTheme.titleLarge
                                      ?.copyWith(fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(width: 4),
                            InfoHint(
                              title: l10n.infoTransferTitle,
                              message: l10n.infoTransferBody,
                            ),
                          ],
                        ),
                        Text(l10n.txTransferSubtitle,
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
                decoration: InputDecoration(
                  labelText: l10n.txTransferSourceLabel,
                  prefixIcon: const Icon(Icons.outbound_outlined),
                ),
                items: [
                  for (final a in accounts)
                    DropdownMenuItem(
                      value: a.id,
                      child: Row(
                        children: [
                          Icon(a.iconData, size: 20, color: Color(a.colorValue)),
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
                decoration: InputDecoration(
                  labelText: l10n.txTransferDestLabel,
                  prefixIcon: const Icon(Icons.inbox_outlined),
                ),
                items: [
                  for (final a in accounts)
                    DropdownMenuItem(
                      value: a.id,
                      child: Row(
                        children: [
                          Icon(a.iconData, size: 20, color: Color(a.colorValue)),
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
                label: l10n.txTransferAmountLabel,
                autofocus: true,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 4,
              child: TextFormField(
                controller: _description,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  labelText: l10n.txTransferDescriptionLabel,
                  hintText: l10n.txTransferDescriptionHint,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredItem(
              index: 5,
              child: AnimatedPressCard(
                borderRadius: BorderRadius.circular(AppRadii.md),
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today_rounded),
                  label: Text(l10n.txDateLabel(Formatters.date(_date))),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(52),
                    alignment: Alignment.centerLeft,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.md),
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
                borderRadius: BorderRadius.circular(AppRadii.lg),
                child: FilledButton.icon(
                  onPressed: _saving ? null : () => _save(accounts),
                  icon: const Icon(Icons.sync_alt_rounded),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadii.lg),
                    ),
                  ),
                  label: _saving
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2.5, color: Colors.white))
                      : Text(l10n.txTransferSubmit,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
