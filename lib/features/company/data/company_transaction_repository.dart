// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/formatters.dart';
import '../../../core/formatting/month_range.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../transactions/domain/transaction.dart' show TxType;
import '../domain/company_tx.dart';

final companyTransactionRepositoryProvider =
    Provider<CompanyTransactionRepository>((ref) {
  return CompanyTransactionRepository(ref.watch(supabaseClientProvider));
});

/// Reads/writes a company's ledger entries. Scoped by `company_id`; RLS also
/// enforces membership server-side. Online-only for now.
class CompanyTransactionRepository {
  CompanyTransactionRepository(this._client);

  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  /// Entries of [companyId] whose `occurred_on` falls in [range], newest first.
  Future<List<CompanyTx>> fetchForMonth(String companyId, MonthRange range) async {
    try {
      final rows = await _client
          .from('company_transactions')
          .select()
          .eq('company_id', companyId)
          .gte('occurred_on', range.startIso)
          .lt('occurred_on', range.endIso)
          .order('occurred_on', ascending: false)
          .order('created_at', ascending: false);
      return rows.cast<Map<String, dynamic>>().map(CompanyTx.fromMap).toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Pending payables/receivables of [companyId] (due bills, unpaid invoices),
  /// earliest due date first — powers the "contas a pagar/receber" card.
  Future<List<CompanyTx>> fetchPending(String companyId) async {
    try {
      final rows = await _client
          .from('company_transactions')
          .select()
          .eq('company_id', companyId)
          .eq('status', 'pending')
          .order('due_date', ascending: true);
      return rows.cast<Map<String, dynamic>>().map(CompanyTx.fromMap).toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Inserts a single entry and returns its new id.
  Future<String> add({
    required String companyId,
    String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    TxType type = TxType.expense,
    DateTime? dueDate,
    CompanyTxStatus status = CompanyTxStatus.settled,
  }) async {
    try {
      final row = await _client
          .from('company_transactions')
          .insert(CompanyTx.insertMap(
            companyId: companyId,
            createdBy: _uid,
            categoryId: categoryId,
            amount: amount,
            description: description,
            occurredOn: occurredOn,
            type: type,
            dueDate: dueDate,
            status: status,
          ))
          .select('id')
          .single();
      return row['id'] as String;
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Updates the editable fields of a single entry.
  Future<void> update({
    required String id,
    String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    required TxType type,
    DateTime? dueDate,
    CompanyTxStatus status = CompanyTxStatus.settled,
  }) async {
    try {
      await _client.from('company_transactions').update({
        'category_id': categoryId,
        'amount': amount,
        'description': description,
        'occurred_on': Formatters.isoDate(occurredOn),
        'type': type.name,
        'due_date': dueDate != null ? Formatters.isoDate(dueDate) : null,
        'status': status.name,
      }).eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Marks a pending payable/receivable as settled.
  Future<void> settle(String id) async {
    try {
      await _client
          .from('company_transactions')
          .update({'status': 'settled'}).eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('company_transactions').delete().eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}
