// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/purchases/premium_access.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/form_fields/date_picker_tile.dart';
import '../../../core/widgets/form_fields/form_type_segment.dart';
import '../../../core/widgets/money_field.dart';
import '../../../core/widgets/month_switcher.dart';
import '../../settings/presentation/premium_screen.dart';
import '../../transactions/domain/transaction.dart' show TxType;
import '../domain/company_category.dart';
import '../domain/company_tx.dart';
import 'company_calendar_screen.dart';
import 'company_categories_controller.dart';
import 'company_drawer.dart';
import 'company_home_screen.dart';
import 'company_providers.dart';
import 'mode_switch_button.dart';

/// Human label for a payment method (pt-BR domain vocabulary).
String paymentMethodLabel(PaymentMethod m) => switch (m) {
      PaymentMethod.dinheiro => 'Dinheiro',
      PaymentMethod.pix => 'Pix',
      PaymentMethod.debito => 'Débito',
      PaymentMethod.credito => 'Crédito',
      PaymentMethod.boleto => 'Boleto',
      PaymentMethod.transferencia => 'Transferência',
      PaymentMethod.cheque => 'Cheque',
    };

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
    final l10n = AppLocalizations.of(context);
    final company = ref.watch(activeCompanyProvider);
    final companiesAsync = ref.watch(myCompaniesProvider);

    // No company resolved yet: distinguish "still loading" from "none created".
    if (company == null) {
      return Scaffold(
        appBar: AppBar(
          title: Text(l10n.companyFallbackTitle),
          actions: const [ModeSwitchButton()],
        ),
        body: companiesAsync.isLoading
            ? const Center(child: CircularProgressIndicator())
            : const _NoCompanyView(),
      );
    }

    final titles = [
      l10n.companyTabHome,
      l10n.companyTabEntries,
      l10n.companyTabPayablesFull,
      l10n.companyTabCalendar,
    ];
    return Scaffold(
      drawer: const CompanyDrawer(),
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
        3 => const CompanyCalendarScreen(),
        _ => const CompanyHomeScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.dashboard_rounded),
              label: l10n.companyTabHome),
          NavigationDestination(
              icon: const Icon(Icons.receipt_long_rounded),
              label: l10n.companyTabEntries),
          NavigationDestination(
              icon: const Icon(Icons.event_note_rounded),
              label: l10n.companyTabPayables),
          NavigationDestination(
              icon: const Icon(Icons.calendar_month_rounded),
              label: l10n.companyTabCalendar),
        ],
      ),
    );
  }
}

class _NoCompanyView extends ConsumerWidget {
  const _NoCompanyView();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.business_center_rounded, size: 48),
            const SizedBox(height: AppSpacing.md),
            Text(l10n.companyNoneTitle,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(l10n.companyNoneBody,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: AppSpacing.lg),
            FilledButton.icon(
              onPressed: () {
                if (ensurePremiumAccess(context,
                    allowed: ref.read(premiumUnlockedProvider))) {
                  showCreateCompanySheet(context, ref);
                }
              },
              icon: const Icon(Icons.add_business_rounded),
              label: Text(l10n.companyCreate),
            ),
          ],
        ),
      ),
    );
  }
}

class _EntriesList extends ConsumerWidget {
  const _EntriesList();

  /// Long-press deletes an entry, but only after an explicit confirmation so a
  /// stray press can't silently drop a ledger row. Confirms with a snackbar.
  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, CompanyTx t) async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        content: Text(l10n.companyDeleteEntry),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l10n.companyDelete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref
        .read(companyTransactionsControllerProvider.notifier)
        .remove(t.id);
    if (context.mounted) {
      showSuccessSnackBar(context, l10n.companyEntryDeleted);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(companyTransactionsControllerProvider);
    return Column(
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: MonthSwitcher(),
        ),
        Expanded(
          child: AsyncValueView<List<CompanyTx>>(
            value: async,
            onRetry: () =>
                ref.invalidate(companyTransactionsControllerProvider),
            data: (txs) {
              if (txs.isEmpty) {
                return Center(child: Text(l10n.companyNoEntries));
              }
              return ListView.separated(
                itemCount: txs.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final t = txs[i];
                  final color =
                      t.isIncome ? AppColors.income : AppColors.expense;
                  return ListTile(
                    leading: Icon(
                        t.isIncome
                            ? Icons.south_west_rounded
                            : Icons.north_east_rounded,
                        color: color),
                    title: Text(t.description.isEmpty ? '—' : t.description),
                    subtitle: Text(switch (t.paymentMethod) {
                      final m? =>
                        '${Formatters.date(t.occurredOn)} · ${paymentMethodLabel(m)}',
                      null => Formatters.date(t.occurredOn),
                    }),
                    trailing: Text(Formatters.money(t.amount),
                        style: TextStyle(
                            color: color, fontWeight: FontWeight.w600)),
                    onTap: () => showCompanyEntrySheet(context, existing: t),
                    onLongPress: () => _confirmDelete(context, ref, t),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }
}

class _PendingList extends ConsumerWidget {
  const _PendingList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final async = ref.watch(companyPendingProvider);
    return AsyncValueView<List<CompanyTx>>(
      value: async,
      onRetry: () => ref.invalidate(companyPendingProvider),
      data: (txs) {
        if (txs.isEmpty) {
          return Center(child: Text(l10n.companyNothingPending));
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
                  ? l10n.companyDueOn(Formatters.date(t.dueDate!))
                  : l10n.companyNoDueDate),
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
                    child: Text(t.isIncome
                        ? l10n.companyMarkReceived
                        : l10n.companyMarkPaid),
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

/// Bottom-sheet form to record a company entry (settled or a pending payable),
/// or to edit [existing] when provided.
Future<void> showCompanyEntrySheet(BuildContext context, {CompanyTx? existing}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CompanyEntryForm(existing: existing),
  );
}

class _CompanyEntryForm extends ConsumerStatefulWidget {
  const _CompanyEntryForm({this.existing});

  final CompanyTx? existing;

  @override
  ConsumerState<_CompanyEntryForm> createState() => _CompanyEntryFormState();
}

class _CompanyEntryFormState extends ConsumerState<_CompanyEntryForm> {
  final _amount = TextEditingController();
  final _desc = TextEditingController();
  TxType _type = TxType.expense;
  String? _categoryId;
  String? _costCenterId;
  bool _pending = false;
  DateTime _date = DateTime.now();
  DateTime? _due;
  bool _saving = false;
  PaymentMethod? _payment;
  bool _proLabore = false;

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _amount.text = e.amount.toStringAsFixed(2).replaceAll('.', ',');
      _desc.text = e.description;
      _type = e.type;
      _pending = e.isPending;
      _date = e.occurredOn;
      _due = e.dueDate;
      _payment = e.paymentMethod;
      _proLabore = e.isProLabore;
      _costCenterId = e.costCenterId;
    }
  }

  @override
  void dispose() {
    _amount.dispose();
    _desc.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amount = Formatters.parseAmount(_amount.text);
    if (amount == null || amount <= 0 || _saving) return;
    // The `on_company_tx_cost_center` trigger would reject this anyway; catching
    // it here turns a server error into the picker's own error text.
    final requiresCentre =
        ref.read(activeCompanyProvider)?.requireCostCenter ?? false;
    if (requiresCentre && _costCenterId == null) {
      setState(() {});
      return;
    }
    setState(() => _saving = true);
    final notifier = ref.read(companyTransactionsControllerProvider.notifier);
    final status =
        _pending ? CompanyTxStatus.pending : CompanyTxStatus.settled;
    final dueDate = _pending ? (_due ?? _date) : null;
    try {
      final existing = widget.existing;
      if (existing != null) {
        await notifier.edit(
          id: existing.id,
          categoryId: _categoryId,
          amount: amount,
          description: _desc.text.trim(),
          occurredOn: _date,
          type: _type,
          dueDate: dueDate,
          status: status,
          paymentMethod: _payment,
          isProLabore: _type == TxType.expense && _proLabore,
          costCenterId: _costCenterId,
        );
      } else {
        await notifier.add(
          categoryId: _categoryId,
          amount: amount,
          description: _desc.text.trim(),
          occurredOn: _date,
          type: _type,
          dueDate: dueDate,
          status: status,
          paymentMethod: _payment,
          isProLabore: _type == TxType.expense && _proLabore,
          costCenterId: _costCenterId,
        );
      }
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets;
    final cats =
        ref.watch(companyCategoriesControllerProvider).asData?.value ??
            const <CompanyCategory>[];
    final centres = ref.watch(activeCostCentersProvider);
    final requiresCentre =
        ref.watch(activeCompanyProvider)?.requireCostCenter ?? false;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.md, AppSpacing.md,
          viewInsets.bottom + AppSpacing.md),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(_isEdit ? l10n.companyEditEntry : l10n.companyEntryNew,
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          FormTypeSegment<TxType>(
            segments: [
              FormSegment(value: TxType.expense, label: l10n.companyOut),
              FormSegment(value: TxType.income, label: l10n.companyIn),
            ],
            selected: _type,
            onChanged: (v) => setState(() => _type = v),
          ),
          const SizedBox(height: AppSpacing.sm),
          MoneyField(controller: _amount, label: l10n.companyAmount),
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _desc,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l10n.companyDescription),
          ),
          if (cats.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration:
                  InputDecoration(labelText: l10n.companyCategoryLabel),
              items: [
                DropdownMenuItem<String?>(
                    value: null, child: Text(l10n.companyNoCategory)),
                for (final c in cats)
                  DropdownMenuItem<String?>(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => _categoryId = v),
            ),
          ],
          if (centres.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String?>(
              initialValue: _costCenterId,
              decoration: InputDecoration(
                labelText: l10n.companyMemberCostCenterLabel,
                // Say it up front when the company demands an allocation,
                // instead of letting the save bounce off the trigger.
                errorText: requiresCentre && _costCenterId == null
                    ? l10n.companyCostCenterRequired
                    : null,
              ),
              items: [
                if (!requiresCentre)
                  DropdownMenuItem<String?>(
                      value: null, child: Text(l10n.companyCostCenterNone)),
                for (final c in centres)
                  DropdownMenuItem<String?>(
                      value: c.id, child: Text(c.label)),
              ],
              onChanged: (v) => setState(() => _costCenterId = v),
            ),
          ],
          const SizedBox(height: AppSpacing.sm),
          DropdownButtonFormField<PaymentMethod?>(
            initialValue: _payment,
            decoration:
                InputDecoration(labelText: l10n.companyPaymentMethod),
            items: [
              DropdownMenuItem<PaymentMethod?>(
                  value: null, child: Text(l10n.companyPaymentNone)),
              for (final m in PaymentMethod.values)
                DropdownMenuItem<PaymentMethod?>(
                    value: m, child: Text(paymentMethodLabel(m))),
            ],
            onChanged: (v) => setState(() => _payment = v),
          ),
          if (_type == TxType.expense)
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _proLabore,
              onChanged: (v) => setState(() => _proLabore = v),
              title: Text(l10n.companyProLabore),
            ),
          const SizedBox(height: AppSpacing.sm),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: _pending,
            onChanged: (v) => setState(() => _pending = v),
            title: Text(l10n.companyIsPayable),
          ),
          if (_pending)
            DatePickerTile(
              title: _due == null
                  ? l10n.companySetDueDate
                  : l10n.companyDueOn(Formatters.date(_due!)),
              initialDate: _due ?? _date,
              onDatePicked: (picked) => setState(() => _due = picked),
            ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            onPressed: _saving ? null : _submit,
            child: _saving
                ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : Text(l10n.companySave),
          ),
        ],
      ),
    );
  }
}
