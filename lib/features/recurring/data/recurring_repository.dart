// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/offline_gateway.dart';
import 'package:saldocerto/core/offline/offline_sort.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';

final recurringRepositoryProvider = Provider<RecurringRepository>((ref) {
  return RecurringRepository(ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

class RecurringRepository {
  RecurringRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  Future<List<RecurringBill>> fetchAll() {
    return _gateway.readList(
      entity: kEntityRecurringBills,
      userId: _uid,
      remote: () async {
        final rows = await _client.from('recurring_bills').select().eq('user_id', _uid).order('due_day');
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityRecurringBills, _uid);
        docs.sort(byDueDayAsc);
        return docs;
      },
      fromMap: RecurringBill.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  Future<void> create(RecurringBill bill) => _gateway.insert(kEntityRecurringBills, _uid, bill.toInsert(_uid));

  Future<void> update(RecurringBill bill) => _gateway.update(kEntityRecurringBills, _uid, bill.id, bill.toUpdate());

  Future<void> delete(String id) => _gateway.delete(kEntityRecurringBills, id);
}
