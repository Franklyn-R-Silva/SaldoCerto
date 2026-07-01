import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/error/error_mapper.dart';
import '../../../core/formatting/month_range.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/transaction.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  return TransactionRepository(ref.watch(supabaseClientProvider));
});

class TransactionRepository {
  TransactionRepository(this._client);

  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  /// Transactions within [range], newest first.
  Future<List<Tx>> fetchForMonth(MonthRange range) async {
    try {
      final rows = await _client
          .from('transactions')
          .select()
          .eq('user_id', _uid)
          .gte('occurred_on', range.startIso)
          .lt('occurred_on', range.endIso)
          .order('occurred_on', ascending: false)
          .order('created_at', ascending: false);
      return rows.map(Tx.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> add({
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    TxType type = TxType.expense,
  }) async {
    try {
      await _client.from('transactions').insert(Tx.insertMap(
            userId: _uid,
            categoryId: categoryId,
            amount: amount,
            description: description,
            occurredOn: occurredOn,
            type: type,
          ));
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('transactions').delete().eq('id', id);
    } catch (e) {
      throw mapError(e);
    }
  }
}
