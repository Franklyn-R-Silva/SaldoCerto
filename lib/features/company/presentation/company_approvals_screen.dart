// Flutter imports:
import 'package:flutter/material.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/l10n/app_localizations.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/widgets/app_snackbar.dart';
import '../../../core/widgets/async_value_view.dart';
import '../../../core/widgets/state_views.dart';
import '../data/company_approval_repository.dart';
import '../domain/company_tx.dart';
import 'company_providers.dart';

String approvalLabel(AppLocalizations l10n, ExpenseApproval status) =>
    switch (status) {
      ExpenseApproval.none => '',
      ExpenseApproval.draft => l10n.companyApprovalStatusDraft,
      ExpenseApproval.submitted => l10n.companyApprovalStatusSubmitted,
      ExpenseApproval.approved => l10n.companyApprovalStatusApproved,
      ExpenseApproval.rejected => l10n.companyApprovalStatusRejected,
      ExpenseApproval.paid => l10n.companyApprovalStatusPaid,
    };

Color approvalColor(ExpenseApproval status) => switch (status) {
      ExpenseApproval.approved || ExpenseApproval.paid => AppColors.income,
      ExpenseApproval.rejected => AppColors.expense,
      _ => AppColors.warning,
    };

/// The expense approval flow: what is waiting on me, and where my own
/// submissions stand.
class CompanyApprovalsScreen extends ConsumerWidget {
  const CompanyApprovalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.companyApprovalsTitle),
          bottom: TabBar(
            tabs: [
              Tab(text: l10n.companyApprovalsTitle),
              Tab(text: l10n.companyMyExpensesTitle),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_PendingTab(), _MineTab()],
        ),
      ),
    );
  }
}

class _PendingTab extends ConsumerWidget {
  const _PendingTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AsyncValueView<List<CompanyTx>>(
      value: ref.watch(companyPendingApprovalsProvider),
      onRetry: () => ref.invalidate(companyPendingApprovalsProvider),
      data: (items) {
        if (items.isEmpty) {
          return EmptyView(
            message: l10n.companyApprovalsEmpty,
            icon: Icons.task_alt_rounded,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: items.length,
          itemBuilder: (context, i) =>
              _ExpenseCard(tx: items[i], showDecisionActions: true),
        );
      },
    );
  }
}

class _MineTab extends ConsumerWidget {
  const _MineTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AsyncValueView<List<CompanyTx>>(
      value: ref.watch(companyMyExpensesInFlowProvider),
      onRetry: () => ref.invalidate(companyMyExpensesInFlowProvider),
      data: (items) {
        if (items.isEmpty) {
          return EmptyView(
            message: l10n.companyMyExpensesEmpty,
            icon: Icons.receipt_long_outlined,
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: items.length,
          itemBuilder: (context, i) =>
              _ExpenseCard(tx: items[i], showDecisionActions: false),
        );
      },
    );
  }
}

/// One expense in the flow. [showDecisionActions] separates the approver's view
/// (approve/reject) from the author's (resubmit after a rejection) — the server
/// would refuse the wrong one anyway, but offering it would be a lie.
class _ExpenseCard extends ConsumerStatefulWidget {
  const _ExpenseCard({required this.tx, required this.showDecisionActions});

  final CompanyTx tx;
  final bool showDecisionActions;

  @override
  ConsumerState<_ExpenseCard> createState() => _ExpenseCardState();
}

class _ExpenseCardState extends ConsumerState<_ExpenseCard> {
  bool _busy = false;

  CompanyApprovalRepository get _repo =>
      ref.read(companyApprovalRepositoryProvider);

  /// Every action goes through here so a slow network cannot double-submit a
  /// decision, and so both queues plus the ledger refresh no matter which side
  /// acted.
  Future<void> _run(Future<void> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      ref.invalidate(companyPendingApprovalsProvider);
      ref.invalidate(companyMyExpensesInFlowProvider);
      ref.invalidate(companyTransactionsControllerProvider);
      if (!mounted) return;
      setState(() => _busy = false);
      showSuccessSnackBar(context, success);
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      showErrorSnackBar(context, localizeError(context, e));
    }
  }

  Future<void> _reject() async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController();
    final reason = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.companyApprovalRejectTitle),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          decoration:
              InputDecoration(labelText: l10n.companyApprovalRejectReasonLabel),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: Text(l10n.companyApprovalReject),
          ),
        ],
      ),
    );
    controller.dispose();
    // The server requires a reason; an empty one is treated as a cancel rather
    // than sent just to bounce back as an error.
    if (reason == null || reason.isEmpty || !mounted) return;
    await _run(
      () => _repo.reject(widget.tx.id, reason),
      l10n.companyApprovalRejected,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tx = widget.tx;
    final centre = ref.watch(costCenterByIdProvider(tx.costCenterId));

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    tx.description.isEmpty
                        ? approvalLabel(l10n, tx.approval)
                        : tx.description,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(
                  Formatters.money(tx.amount),
                  style: Theme.of(context)
                      .textTheme
                      .titleSmall
                      ?.copyWith(color: AppColors.expense),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              [
                Formatters.date(tx.occurredOn),
                if (centre != null) centre.label,
                approvalLabel(l10n, tx.approval),
              ].where((s) => s.isNotEmpty).join(' · '),
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: approvalColor(tx.approval)),
            ),
            if (tx.rejectionReason case final String reason
                when reason.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                reason,
                style: Theme.of(context)
                    .textTheme
                    .bodySmall
                    ?.copyWith(color: AppColors.expense),
              ),
            ],
            const SizedBox(height: AppSpacing.sm),
            if (_busy)
              const LinearProgressIndicator()
            else
              Wrap(
                spacing: AppSpacing.sm,
                children: [
                  if (widget.showDecisionActions) ...[
                    FilledButton.tonalIcon(
                      onPressed: () => _run(
                        () => _repo.approve(tx.id),
                        l10n.companyApprovalApproved,
                      ),
                      icon: const Icon(Icons.check_rounded),
                      label: Text(l10n.companyApprovalApprove),
                    ),
                    TextButton.icon(
                      style: TextButton.styleFrom(
                          foregroundColor: AppColors.expense),
                      onPressed: _reject,
                      icon: const Icon(Icons.close_rounded),
                      label: Text(l10n.companyApprovalReject),
                    ),
                  ],
                  if (tx.approval == ExpenseApproval.approved)
                    FilledButton.tonalIcon(
                      onPressed: () => _run(
                        () => _repo.markPaid(tx.id),
                        l10n.companyApprovalPaid,
                      ),
                      icon: const Icon(Icons.payments_outlined),
                      label: Text(l10n.companyApprovalMarkPaid),
                    ),
                  if (!widget.showDecisionActions && tx.approval.canSubmit)
                    FilledButton.tonalIcon(
                      onPressed: () => _run(
                        () => _repo.submit(tx.id),
                        l10n.companyApprovalSubmitted,
                      ),
                      icon: const Icon(Icons.send_rounded),
                      label: Text(l10n.companyApprovalSubmit),
                    ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
