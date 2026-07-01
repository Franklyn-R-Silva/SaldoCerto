// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../data/recurring_repository.dart';
import '../domain/recurring_bill.dart';

final recurringControllerProvider =
    AsyncNotifierProvider<RecurringController, List<RecurringBill>>(
        RecurringController.new);

class RecurringController extends AsyncNotifier<List<RecurringBill>> {
  RecurringRepository get _repo => ref.read(recurringRepositoryProvider);

  @override
  Future<List<RecurringBill>> build() => _repo.fetchAll();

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

  Future<void> toggleActive(RecurringBill bill) async {
    await _repo.update(bill.copyWith(active: !bill.active));
    await _reload();
  }

  Future<void> _reload() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_repo.fetchAll);
  }
}

/// Sum of active bills — the expected fixed outflow for a month.
final monthlyBillsTotalProvider = Provider<double>((ref) {
  final bills = ref.watch(recurringControllerProvider).asData?.value ?? [];
  return bills
      .where((b) => b.active)
      .fold<double>(0, (sum, b) => sum + b.amount);
});
