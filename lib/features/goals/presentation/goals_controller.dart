// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../../core/supabase/supabase_providers.dart';
import '../../transactions/data/transaction_repository.dart';
import '../../transactions/domain/transaction.dart';
import '../../transactions/presentation/transactions_controller.dart';
import '../data/goals_repository.dart';
import '../domain/savings_goal.dart';

final goalsControllerProvider =
    AsyncNotifierProvider<GoalsController, List<SavingsGoal>>(
        GoalsController.new);

class GoalsController extends AsyncNotifier<List<SavingsGoal>> {
  GoalsRepository get _repo => ref.read(goalsRepositoryProvider);

  @override
  Future<List<SavingsGoal>> build() {
    ref.watch(authUserIdProvider); // refetch on account change
    return _repo.fetchAll();
  }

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

  /// Guarda [amount] numa meta: soma ao total guardado E registra uma despesa
  /// datada de hoje, para que o dinheiro guardado saia do saldo disponível do
  /// mês (o dashboard calcula o saldo a partir das transações). [amount] > 0.
  ///
  /// Nota: a despesa e o `saved_amount` são tabelas separadas; excluir a
  /// transação manualmente não reduz o total guardado da meta. A unificação
  /// exigiria uma FK `goal_id` nas transações (fora do escopo atual).
  Future<void> deposit(SavingsGoal goal, double amount) async {
    await _repo.update(
        goal.copyWith(savedAmount: goal.savedAmount + amount));
    await ref.read(transactionRepositoryProvider).add(
          categoryId: null,
          amount: amount,
          description: 'Guardado: ${goal.name}',
          occurredOn: DateTime.now(),
          type: TxType.expense,
        );
    // reloadSilently (not invalidate) so derived providers don't momentarily
    // see an empty list — that would flash loading and fire spurious alerts.
    await ref.read(transactionsControllerProvider.notifier).reloadSilently();
    await _reload();
  }

  Future<void> _reload() async {
    // Keep the current list visible while refetching (no spinner flash).
    state = await AsyncValue.guard(_repo.fetchAll);
  }
}
