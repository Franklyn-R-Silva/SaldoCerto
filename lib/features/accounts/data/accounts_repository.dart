// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/error/failure.dart';
import '../../../core/offline/offline_entities.dart';
import '../../../core/offline/offline_gateway.dart';
import '../../../core/offline/offline_sort.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/account.dart';

final accountsRepositoryProvider = Provider<AccountsRepository>((ref) {
  return AccountsRepository(
      ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

class AccountsRepository {
  AccountsRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  Future<List<Account>> fetchAll() {
    return _gateway.readList(
      entity: kEntityAccounts,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('accounts')
            .select()
            .eq('user_id', _uid)
            .order('created_at');
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityAccounts, _uid);
        docs.sort(byCreatedAtAsc);
        return docs;
      },
      fromMap: Account.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// Current all-time balance per account (keyed by account id): opening
  /// balance + every income − every expense.
  ///
  /// Online this comes from the `account_balances` view. The view isn't
  /// mirrored (it's server-computed), so offline the same figure is recomputed
  /// in Dart from the cached `accounts` and `transactions` tables.
  Future<Map<String, double>> fetchBalances() async {
    try {
      final rows = await _client
          .from('account_balances')
          .select('account_id, balance')
          .eq('user_id', _uid);
      return {
        for (final r in rows)
          r['account_id'] as String: (r['balance'] as num?)?.toDouble() ?? 0,
      };
    } catch (e) {
      final failure = mapError(e);
      if (failure.code != FailureCode.network || !_gateway.isOfflineCapable) {
        throw failure;
      }
      return _computeBalancesFromCache();
    }
  }

  /// Rebuilds [fetchBalances] from the local mirror — mirrors the SQL view's
  /// arithmetic (opening balance ± each leg's amount by type).
  Future<Map<String, double>> _computeBalancesFromCache() async {
    final accounts = await _gateway.cachedDocs(kEntityAccounts, _uid);
    final txs = await _gateway.cachedDocs(kEntityTransactions, _uid);
    final balances = <String, double>{
      for (final a in accounts)
        a['id'] as String: (a['opening_balance'] as num?)?.toDouble() ?? 0,
    };
    for (final t in txs) {
      final accountId = t['account_id'] as String?;
      if (accountId == null || !balances.containsKey(accountId)) continue;
      final amount = (t['amount'] as num?)?.toDouble() ?? 0;
      if (t['type'] == 'income') {
        balances[accountId] = balances[accountId]! + amount;
      } else if (t['type'] == 'expense') {
        balances[accountId] = balances[accountId]! - amount;
      }
    }
    return balances;
  }

  Future<void> create(Account account) =>
      _gateway.insert(kEntityAccounts, _uid, account.toInsert(_uid));

  Future<void> update(Account account) =>
      _gateway.update(kEntityAccounts, _uid, account.id, account.toUpdate());

  Future<void> delete(String id) => _gateway.delete(kEntityAccounts, id);
}
