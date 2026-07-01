// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/savings_goal.dart';

final goalsRepositoryProvider = Provider<GoalsRepository>((ref) {
  return GoalsRepository(ref.watch(supabaseClientProvider));
});

class GoalsRepository {
  GoalsRepository(this._client);

  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  Future<List<SavingsGoal>> fetchAll() async {
    try {
      final rows = await _client
          .from('savings_goals')
          .select()
          .eq('user_id', _uid)
          .order('created_at');
      return rows.map(SavingsGoal.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> create(SavingsGoal goal) async {
    try {
      await _client.from('savings_goals').insert(goal.toInsert(_uid));
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> update(SavingsGoal goal) async {
    try {
      await _client
          .from('savings_goals')
          .update(goal.toUpdate())
          .eq('id', goal.id);
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('savings_goals').delete().eq('id', id);
    } catch (e) {
      throw mapError(e);
    }
  }
}
