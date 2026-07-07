// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/goals/data/goals_repository.dart';
import 'package:saldocerto/features/goals/domain/savings_goal.dart';
import 'package:saldocerto/features/goals/presentation/goals_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/transaction.dart';

class _MockGoalsRepo extends Mock implements GoalsRepository {}

class _MockTxRepo extends Mock implements TransactionRepository {}

void main() {
  setUpAll(() {
    registerFallbackValue(
        const SavingsGoal(id: '', name: '', targetAmount: 0, savedAmount: 0));
    registerFallbackValue(DateTime(2020));
    registerFallbackValue(MonthRange(DateTime(2020)));
    registerFallbackValue(TxType.expense);
  });

  test('deposit adds to saved amount and logs a dated expense', () async {
    final goalsRepo = _MockGoalsRepo();
    final txRepo = _MockTxRepo();
    when(() => goalsRepo.fetchAll()).thenAnswer((_) async => []);
    when(() => goalsRepo.update(any())).thenAnswer((_) async {});
    when(() => txRepo.fetchForMonth(any())).thenAnswer((_) async => <Tx>[]);
    when(() => txRepo.add(
          categoryId: any(named: 'categoryId'),
          amount: any(named: 'amount'),
          description: any(named: 'description'),
          occurredOn: any(named: 'occurredOn'),
          type: any(named: 'type'),
        )).thenAnswer((_) async => 'tx-id');

    final c = ProviderContainer(overrides: [
      goalsRepositoryProvider.overrideWithValue(goalsRepo),
      transactionRepositoryProvider.overrideWithValue(txRepo),
      authUserIdProvider.overrideWithValue('test-user'),
    ]);
    addTearDown(c.dispose);
    await c.read(goalsControllerProvider.future);

    const goal = SavingsGoal(
        id: 'g1', name: 'Fundo', targetAmount: 1000, savedAmount: 200);
    await c.read(goalsControllerProvider.notifier).deposit(goal, 50);

    // saved_amount grew by the deposit.
    final captured = verify(() => goalsRepo.update(captureAny())).captured;
    expect((captured.single as SavingsGoal).savedAmount, 250);

    // An expense was logged so the money leaves the month's balance.
    verify(() => txRepo.add(
          categoryId: null,
          amount: 50,
          description: 'Guardado: Fundo',
          occurredOn: any(named: 'occurredOn'),
          type: TxType.expense,
        )).called(1);
  });

  test('add/remove delegate to the repository and reload', () async {
    final goalsRepo = _MockGoalsRepo();
    when(() => goalsRepo.fetchAll()).thenAnswer((_) async => []);
    when(() => goalsRepo.create(any())).thenAnswer((_) async {});
    when(() => goalsRepo.delete(any())).thenAnswer((_) async {});

    final c = ProviderContainer(overrides: [
      goalsRepositoryProvider.overrideWithValue(goalsRepo),
      authUserIdProvider.overrideWithValue('test-user'),
    ]);
    addTearDown(c.dispose);
    await c.read(goalsControllerProvider.future);

    const goal = SavingsGoal(
        id: 'g1', name: 'Trip', targetAmount: 500, savedAmount: 0);
    await c.read(goalsControllerProvider.notifier).add(goal);
    await c.read(goalsControllerProvider.notifier).remove('g1');

    verify(() => goalsRepo.create(goal)).called(1);
    verify(() => goalsRepo.delete('g1')).called(1);
  });
}
