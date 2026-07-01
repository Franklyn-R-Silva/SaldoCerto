// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/recurring_bill.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository(ref.watch(supabaseClientProvider));
});

class RecurringRepository {
  RecurringRepository(this._client);

  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  Future<List<RecurringBill>> fetchAll() async {
    try {
      final rows = await _client
          .from('recurring_bills')
          .select()
          .eq('user_id', _uid)
          .order('due_day');
      return rows.map(RecurringBill.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> create(RecurringBill bill) async {
    try {
      await _client.from('recurring_bills').insert(bill.toInsert(_uid));
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> update(RecurringBill bill) async {
    try {
      await _client
          .from('recurring_bills')
          .update(bill.toUpdate())
          .eq('id', bill.id);
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('recurring_bills').delete().eq('id', id);
    } catch (e) {
      throw mapError(e);
    }
  }
}
