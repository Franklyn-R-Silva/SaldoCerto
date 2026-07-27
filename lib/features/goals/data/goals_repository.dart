// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import 'package:saldocerto/core/offline/offline_entities.dart';
import 'package:saldocerto/core/offline/offline_gateway.dart';
import 'package:saldocerto/core/offline/offline_sort.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/goals/domain/models/savings_goal.dart';

final goalsRepositoryProvider = Provider<GoalsRepository>((ref) {
  return GoalsRepository(ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

class GoalsRepository {
  GoalsRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  Future<List<SavingsGoal>> fetchAll() {
    return _gateway.readList(
      entity: kEntitySavingsGoals,
      userId: _uid,
      remote: () async {
        final rows = await _client.from('savings_goals').select().eq('user_id', _uid).order('created_at');
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntitySavingsGoals, _uid);
        docs.sort(byCreatedAtAsc);
        return docs;
      },
      fromMap: SavingsGoal.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  Future<void> create(SavingsGoal goal) => _gateway.insert(kEntitySavingsGoals, _uid, goal.toInsert(_uid));

  Future<void> update(SavingsGoal goal) => _gateway.update(kEntitySavingsGoals, _uid, goal.id, goal.toUpdate());

  Future<void> delete(String id) => _gateway.delete(kEntitySavingsGoals, id);
}
