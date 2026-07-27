// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/session/app_context.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/company/application/company_providers.dart';
import 'package:saldocerto/features/company/data/company_recurring_repository.dart';
import 'package:saldocerto/features/company/domain/models/company_recurring_bill.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart' show selectedMonthProvider;
import 'package:saldocerto/features/transactions/domain/models/transaction.dart' show TxType;

/// The active company's recurring bill templates. Re-keyed on account + active
/// company so it never serves another account's or company's list from cache.
final companyRecurringControllerProvider =
    AsyncNotifierProvider<CompanyRecurringController, List<CompanyRecurringBill>>(CompanyRecurringController.new);

class CompanyRecurringController extends AsyncNotifier<List<CompanyRecurringBill>> {
  CompanyRecurringRepository get _repo => ref.read(companyRecurringRepositoryProvider);
  String? get _companyId => ref.read(activeContextProvider).companyId;

  @override
  Future<List<CompanyRecurringBill>> build() {
    ref.watch(authUserIdProvider);
    final companyId = ref.watch(activeContextProvider).companyId;
    if (companyId == null) return Future.value(const []);
    return _repo.fetch(companyId);
  }

  Future<void> addBill({
    String? categoryId,
    required String name,
    required double amount,
    TxType type = TxType.expense,
    required int dueDay,
  }) async {
    final companyId = _companyId;
    if (companyId == null) return;
    await _repo.add(
      companyId: companyId,
      categoryId: categoryId,
      name: name,
      amount: amount,
      type: type,
      dueDay: dueDay,
    );
    await _reload();
  }

  Future<void> editBill({
    required String id,
    String? categoryId,
    required String name,
    required double amount,
    required TxType type,
    required int dueDay,
  }) async {
    await _repo.update(id: id, categoryId: categoryId, name: name, amount: amount, type: type, dueDay: dueDay);
    await _reload();
  }

  Future<void> toggleActive(String id, bool active) async {
    await _repo.setActive(id, active);
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await _reload();
  }

  /// Generates a pending `company_transactions` entry for the selected month
  /// from every active bill that has not been posted yet this month. Returns how
  /// many were created (0 when nothing was due or all were already posted).
  Future<int> generateForMonth() async {
    if (_companyId == null) return 0;
    final month = ref.read(selectedMonthProvider);
    final bills = state.asData?.value ?? const <CompanyRecurringBill>[];
    final existing = ref.read(companyTransactionsControllerProvider).asData?.value ?? const <CompanyTx>[];
    final pending = billsToGenerate(bills, existing);
    if (pending.isEmpty) return 0;
    final txNotifier = ref.read(companyTransactionsControllerProvider.notifier);
    for (final b in pending) {
      final due = recurringDueDate(b.dueDay, month);
      await txNotifier.add(
        categoryId: b.categoryId,
        amount: b.amount,
        description: b.name,
        occurredOn: due,
        type: b.type,
        dueDate: due,
        status: CompanyTxStatus.pending,
      );
    }
    ref.invalidate(companyPendingProvider);
    return pending.length;
  }

  Future<void> _reload() async {
    final companyId = _companyId;
    if (companyId == null) return;
    state = await AsyncValue.guard(() => _repo.fetch(companyId));
  }
}
