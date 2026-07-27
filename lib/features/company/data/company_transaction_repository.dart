// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../../core/formatting/month_range.dart';
import '../../../core/offline/offline_entities.dart';
import '../../../core/offline/offline_gateway.dart';
import '../../../core/offline/offline_sort.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../../transactions/domain/transaction.dart' show TxType;
import '../domain/company_tx.dart';

final companyTransactionRepositoryProvider =
    Provider<CompanyTransactionRepository>((ref) {
  return CompanyTransactionRepository(
      ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

/// Reads/writes a company's ledger entries. Routed through the [OfflineGateway]
/// so reads fall back to the local mirror when offline and writes queue for
/// replay. `company_transactions` is a company-shared table (RLS-scoped by
/// membership); the mirror is scoped by the signed-in user, and every read
/// filters by `company_id`, so company A's rows never leak into company B.
class CompanyTransactionRepository {
  CompanyTransactionRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  /// Entries of [companyId] whose `occurred_on` falls in [range], newest first.
  Future<List<CompanyTx>> fetchForMonth(String companyId, MonthRange range) {
    return _gateway.readList(
      entity: kEntityCompanyTransactions,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('company_transactions')
            .select()
            .eq('company_id', companyId)
            .gte('occurred_on', range.startIso)
            .lt('occurred_on', range.endIso)
            .order('occurred_on', ascending: false)
            .order('created_at', ascending: false);
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs =
            await _gateway.cachedDocs(kEntityCompanyTransactions, _uid);
        return docs.where((d) {
          if (d['company_id'] != companyId) return false;
          final on = d['occurred_on'] as String?;
          return on != null &&
              on.compareTo(range.startIso) >= 0 &&
              on.compareTo(range.endIso) < 0;
        }).toList()
          ..sort(byOccurredThenCreatedDesc);
      },
      fromMap: CompanyTx.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// Settled income entries of [companyId] in the year-to-date window
  /// [Jan 1 of asOf's year, first day after asOf's month), used to project
  /// annual revenue from the actual run rate instead of one month × 12.
  Future<List<CompanyTx>> fetchSettledIncomeYtd(String companyId, DateTime asOf) {
    final startIso = Formatters.isoDate(DateTime(asOf.year, 1, 1));
    final endIso = Formatters.isoDate(DateTime(asOf.year, asOf.month + 1, 1));
    return _gateway.readList(
      entity: kEntityCompanyTransactions,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('company_transactions')
            .select()
            .eq('company_id', companyId)
            .eq('status', 'settled')
            .eq('type', 'income')
            .gte('occurred_on', startIso)
            .lt('occurred_on', endIso);
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs =
            await _gateway.cachedDocs(kEntityCompanyTransactions, _uid);
        return docs.where((d) {
          if (d['company_id'] != companyId) return false;
          if (d['status'] != 'settled' || d['type'] != 'income') return false;
          final on = d['occurred_on'] as String?;
          return on != null &&
              on.compareTo(startIso) >= 0 &&
              on.compareTo(endIso) < 0;
        }).toList();
      },
      fromMap: CompanyTx.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// Pending payables/receivables of [companyId] (earliest due date first).
  Future<List<CompanyTx>> fetchPending(String companyId) {
    return _gateway.readList(
      entity: kEntityCompanyTransactions,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('company_transactions')
            .select()
            .eq('company_id', companyId)
            .eq('status', 'pending')
            .order('due_date', ascending: true);
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs =
            await _gateway.cachedDocs(kEntityCompanyTransactions, _uid);
        return docs
            .where((d) =>
                d['company_id'] == companyId && d['status'] == 'pending')
            .toList()
          ..sort((a, b) {
            final da = (a['due_date'] as String?) ?? '';
            final db = (b['due_date'] as String?) ?? '';
            return da.compareTo(db);
          });
      },
      fromMap: CompanyTx.fromMap,
      idOf: (d) => d['id'] as String,
    );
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
    PaymentMethod? paymentMethod,
    bool isProLabore = false,
    String? costCenterId,
  }) {
    return _gateway.insert(
      kEntityCompanyTransactions,
      _uid,
      CompanyTx.insertMap(
        companyId: companyId,
        createdBy: _uid,
        categoryId: categoryId,
        amount: amount,
        description: description,
        occurredOn: occurredOn,
        type: type,
        dueDate: dueDate,
        status: status,
        paymentMethod: paymentMethod,
        isProLabore: isProLabore,
        costCenterId: costCenterId,
      ),
    );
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
    PaymentMethod? paymentMethod,
    bool isProLabore = false,
    String? costCenterId,
  }) {
    return _gateway.update(kEntityCompanyTransactions, _uid, id, {
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'occurred_on': Formatters.isoDate(occurredOn),
      'type': type.name,
      'due_date': dueDate != null ? Formatters.isoDate(dueDate) : null,
      'status': status.name,
      'payment_method': paymentMethod?.name,
      'is_pro_labore': isProLabore,
      'cost_center_id': costCenterId,
      // `approval_status` is never patched from here — only the 0041 RPCs move
      // it, and the `company tx update` policy rejects edits once submitted.
    });
  }

  /// Marks a pending payable/receivable as settled.
  Future<void> settle(String id) {
    return _gateway
        .update(kEntityCompanyTransactions, _uid, id, {'status': 'settled'});
  }

  Future<void> delete(String id) =>
      _gateway.delete(kEntityCompanyTransactions, id);
}
