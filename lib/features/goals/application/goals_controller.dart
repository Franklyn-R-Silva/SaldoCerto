// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/app/locale_provider.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/budget/data/category_repository.dart';
import 'package:saldocerto/features/goals/data/goals_repository.dart';
import 'package:saldocerto/features/goals/domain/models/savings_goal.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';
import 'package:saldocerto/l10n/l10n_resolver.dart';

final goalsControllerProvider = AsyncNotifierProvider<GoalsController, List<SavingsGoal>>(GoalsController.new);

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

  /// Saves [amount] into a goal: adds it to the saved total AND records an
  /// expense dated today, so the saved money leaves the month's available
  /// balance (the dashboard computes the balance from transactions). [amount] > 0.
  ///
  /// The deposit goes to the savings category (bucket = savings), so it lands
  /// in the "Poupança" bucket of the 50/30/20 method instead of vanishing as an
  /// uncategorized expense.
  ///
  /// Note: the expense and `saved_amount` live in separate tables; deleting the
  /// transaction by hand does not reduce the goal's saved total. Unifying them
  /// would need a `goal_id` FK on transactions (out of scope for now).
  Future<void> deposit(SavingsGoal goal, double amount) async {
    final l10n = resolveL10n(ref.read(localeProvider));
    final txRepo = ref.read(transactionRepositoryProvider);
    final savingsCategoryId = await ref
        .read(categoryRepositoryProvider)
        .ensureSavingsCategoryId(l10n.onboardingCategorySavings);
    // The expense and `saved_amount` live in separate tables with no server-side
    // transaction. Write the expense first and capture its id, then credit the
    // goal; if crediting fails, compensate by deleting the just-created expense
    // so the two can never desynchronize (best-effort atomicity — full atomicity
    // would need a Supabase RPC).
    final txId = await txRepo.add(
      categoryId: savingsCategoryId,
      amount: amount,
      description: 'Guardado: ${goal.name}',
      occurredOn: DateTime.now(),
      type: TxType.expense,
    );
    try {
      await _repo.update(goal.copyWith(savedAmount: goal.savedAmount + amount));
    } catch (e) {
      await txRepo.delete(txId); // roll back the orphan expense
      rethrow;
    }
    // The savings category may have just been created — refresh so it appears
    // in the budget list and the 50/30/20 bucket picks up the deposit.
    ref.invalidate(categoriesControllerProvider);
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
