// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/account.dart';

final accountsRepositoryProvider = Provider<AccountsRepository>((ref) {
  return AccountsRepository(ref.watch(supabaseClientProvider));
});

class AccountsRepository {
  AccountsRepository(this._client);

  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  Future<List<Account>> fetchAll() async {
    try {
      final rows = await _client
          .from('accounts')
          .select()
          .eq('user_id', _uid)
          .order('created_at');
      return rows.map(Account.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> create(Account account) async {
    try {
      await _client.from('accounts').insert(account.toInsert(_uid));
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> update(Account account) async {
    try {
      await _client
          .from('accounts')
          .update(account.toUpdate())
          .eq('id', account.id);
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('accounts').delete().eq('id', id);
    } catch (e) {
      throw mapError(e);
    }
  }
}
