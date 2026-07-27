// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/error/error_mapper.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/company/domain/models/company_recurring_bill.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart' show TxType;

final companyRecurringRepositoryProvider = Provider<CompanyRecurringRepository>((ref) {
  return CompanyRecurringRepository(ref.watch(supabaseClientProvider));
});

/// Reads/writes a company's recurring bill templates. These are low-frequency
/// configuration rows, so — like the membership methods — they hit Supabase
/// directly (no offline mirror); RLS (`is_company_member`) scopes them and
/// errors become a [Failure] via [mapError].
class CompanyRecurringRepository {
  CompanyRecurringRepository(this._client);

  final SupabaseClient _client;

  Future<List<CompanyRecurringBill>> fetch(String companyId) async {
    try {
      final rows = await _client
          .from('company_recurring_bills')
          .select()
          .eq('company_id', companyId)
          .order('due_day', ascending: true);
      return rows.cast<Map<String, dynamic>>().map(CompanyRecurringBill.fromMap).toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> add({
    required String companyId,
    String? categoryId,
    required String name,
    required double amount,
    TxType type = TxType.expense,
    required int dueDay,
  }) async {
    try {
      await _client
          .from('company_recurring_bills')
          .insert(
            CompanyRecurringBill.insertMap(
              companyId: companyId,
              categoryId: categoryId,
              name: name,
              amount: amount,
              type: type,
              dueDay: dueDay,
            ),
          );
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> update({
    required String id,
    String? categoryId,
    required String name,
    required double amount,
    required TxType type,
    required int dueDay,
  }) async {
    try {
      await _client
          .from('company_recurring_bills')
          .update({'category_id': categoryId, 'name': name, 'amount': amount, 'type': type.name, 'due_day': dueDay})
          .eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> setActive(String id, bool active) async {
    try {
      await _client.from('company_recurring_bills').update({'active': active}).eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('company_recurring_bills').delete().eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}
