// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../data/goals_repository.dart';
import '../domain/savings_goal.dart';

final goalsControllerProvider =
    AsyncNotifierProvider<GoalsController, List<SavingsGoal>>(
        GoalsController.new);

class GoalsController extends AsyncNotifier<List<SavingsGoal>> {
  GoalsRepository get _repo => ref.read(goalsRepositoryProvider);

  @override
  Future<List<SavingsGoal>> build() => _repo.fetchAll();

  Future<void> add(SavingsGoal goal) async {
    await _repo.create(goal);
    await _reload();
  }

  Future<void> edit(SavingsGoal goal) async {
    await _repo.update(goal);
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await _reload();
  }

  /// Adds [amount] to a goal's saved total (can be negative to withdraw).
  Future<void> deposit(SavingsGoal goal, double amount) async {
    final updated = (goal.savedAmount + amount).clamp(0, double.infinity);
    await _repo.update(goal.copyWith(savedAmount: updated.toDouble()));
    await _reload();
  }

  Future<void> _reload() async {
    // Keep the current list visible while refetching (no spinner flash).
    state = await AsyncValue.guard(_repo.fetchAll);
  }
}
