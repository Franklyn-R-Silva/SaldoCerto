// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/recurring/data/recurring_repository.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';

final recurringControllerProvider = AsyncNotifierProvider<RecurringController, List<RecurringBill>>(
  RecurringController.new,
);

class RecurringController extends AsyncNotifier<List<RecurringBill>> {
  RecurringRepository get _repo => ref.read(recurringRepositoryProvider);

  @override
  Future<List<RecurringBill>> build() {
    ref.watch(authUserIdProvider); // refetch on account change
    return _repo.fetchAll();
  }

  Future<void> add(RecurringBill bill) async {
    await _repo.create(bill);
    await _reload();
  }

  Future<void> edit(RecurringBill bill) async {
    await _repo.update(bill);
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await _reload();
  }

  Future<void> _reload() async {
    // Keep the current list visible while refetching (no spinner flash).
    state = await AsyncValue.guard(_repo.fetchAll);
  }
}

/// Expected fixed outflow for the **current** month (respects pause + period).
/// Used on the recurring screen header. The dashboard uses its own selected-month
/// version (`fixedBillsProvider`).
final monthlyBillsTotalProvider = Provider<double>((ref) {
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  final now = DateTime.now();
  final month = DateTime(now.year, now.month, 1);
  return bills.where((b) => b.isExpense && b.isActiveInMonth(month)).fold<double>(0, (sum, b) => sum + b.amount);
});

/// Expected recurring inflow for the **current** month (respects pause + period).
final monthlyIncomeTotalProvider = Provider<double>((ref) {
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  final now = DateTime.now();
  final month = DateTime(now.year, now.month, 1);
  return bills.where((b) => b.isIncome && b.isActiveInMonth(month)).fold<double>(0, (sum, b) => sum + b.amount);
});
