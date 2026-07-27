// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/company_expense_event.dart';
import '../domain/company_tx.dart';

final companyApprovalRepositoryProvider =
    Provider<CompanyApprovalRepository>((ref) {
  return CompanyApprovalRepository(ref.watch(supabaseClientProvider));
});

/// Drives the expense approval flow (migration 0041).
///
/// Unlike every other company repository, this one talks to Supabase directly
/// instead of going through the `OfflineGateway`. That is deliberate: an
/// approval queued offline would tell the approver "done" and could then fail
/// on replay — against a spending limit that changed, or an entry someone else
/// already decided. A decision either happens against the live database or it
/// does not happen. Offline, these calls surface as a normal network failure.
///
/// None of the state transitions are plain UPDATEs, because `approval_status`
/// is not client-writable — the RPCs are SECURITY DEFINER and check the
/// reporting line and the spending limit server-side.
class CompanyApprovalRepository {
  CompanyApprovalRepository(this._client);

  final SupabaseClient _client;

  /// Everything waiting on the signed-in user's decision. The RPC is
  /// `security invoker`, so RLS still applies and it only adds the "can I
  /// approve this one?" filter — the limit rule lives in one place, the server.
  Future<List<CompanyTx>> pendingApprovals(String companyId) async {
    try {
      final rows = await _client.rpc<dynamic>(
        'company_expenses_to_approve',
        params: {'p_cid': companyId},
      );
      return (rows as List)
          .cast<Map<String, dynamic>>()
          .map(CompanyTx.fromMap)
          .toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// The author's own entries that are somewhere in the flow.
  Future<List<CompanyTx>> myExpensesInFlow(String companyId) async {
    try {
      final rows = await _client
          .from('company_transactions')
          .select()
          .eq('company_id', companyId)
          .eq('created_by', requireUserId(_client))
          .neq('approval_status', 'none')
          .order('submitted_at', ascending: false);
      return rows.cast<Map<String, dynamic>>().map(CompanyTx.fromMap).toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// The audit trail of one expense, oldest first.
  Future<List<CompanyExpenseEvent>> history(String expenseId) async {
    try {
      final rows = await _client
          .from('company_expense_events')
          .select()
          .eq('expense_id', expenseId)
          .order('created_at');
      return rows
          .cast<Map<String, dynamic>>()
          .map(CompanyExpenseEvent.fromMap)
          .toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> submit(String expenseId) =>
      _call('company_expense_submit', {'p_tx': expenseId});

  Future<void> approve(String expenseId, {String? note}) =>
      _call('company_expense_approve', {'p_tx': expenseId, 'p_note': note});

  /// [reason] is required by the server — an approver has to say why, so the
  /// author knows what to fix before resubmitting.
  Future<void> reject(String expenseId, String reason) =>
      _call('company_expense_reject', {'p_tx': expenseId, 'p_reason': reason});

  /// Closes the loop: marks the expense paid AND settles it in the ledger, so
  /// the DRE and cash flow pick it up.
  Future<void> markPaid(String expenseId) =>
      _call('company_expense_mark_paid', {'p_tx': expenseId});

  Future<void> _call(String fn, Map<String, dynamic> params) async {
    try {
      await _client.rpc<dynamic>(fn, params: params);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}
