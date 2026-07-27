// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/accounts/application/accounts_controller.dart';
import 'package:saldocerto/features/budget/application/categories_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// The month currently in focus across the app (dashboard + lists).
final selectedMonthProvider = NotifierProvider<SelectedMonth, DateTime>(SelectedMonth.new);

class SelectedMonth extends Notifier<DateTime> {
  @override
  DateTime build() {
    // Reset to the current month when the account changes, so a new sign-in
    // never lands on the month the previous user was browsing.
    ref.watch(authUserIdProvider);
    final now = DateTime.now();
    return DateTime(now.year, now.month, 1);
  }

  void next() => state = DateTime(state.year, state.month + 1, 1);
  void previous() => state = DateTime(state.year, state.month - 1, 1);

  /// Jump to an arbitrary month (normalized to the 1st), e.g. from the picker.
  void set(DateTime value) => state = DateTime(value.year, value.month, 1);
}

/// Transactions for the selected month.
final transactionsControllerProvider = AsyncNotifierProvider<TransactionsController, List<Tx>>(
  TransactionsController.new,
);

class TransactionsController extends AsyncNotifier<List<Tx>> {
  TransactionRepository get _repo => ref.read(transactionRepositoryProvider);

  /// The credit-card closing day for [accountId] (null for non-cards or none),
  /// so the repository can compute the invoice-month competence of a purchase.
  int? _closingDayFor(String? accountId) {
    if (accountId == null) return null;
    final account = ref.read(accountLookupProvider)[accountId];
    return account != null && account.isCard ? account.closingDay : null;
  }

  @override
  Future<List<Tx>> build() {
    // Refetch when the signed-in account changes, so logging out (which wipes
    // the local mirror) then back in reloads fresh data instead of keeping the
    // previous session's rows (or none).
    ref.watch(authUserIdProvider);
    final month = ref.watch(selectedMonthProvider);
    return _repo.fetchForMonth(MonthRange(month));
  }

  /// Adds a transaction and returns its new id (used for one-tap "undo").
  Future<String> add({
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    TxType type = TxType.expense,
    String? accountId,
    List<String> tags = const [],
  }) async {
    final id = await _repo.add(
      categoryId: categoryId,
      amount: amount,
      description: description,
      occurredOn: occurredOn,
      type: type,
      accountId: accountId,
      closingDay: _closingDayFor(accountId),
      tags: tags,
    );
    await _reload();
    return id;
  }

  /// Adds an installment purchase spread across [count] months.
  Future<void> addInstallments({
    required String? categoryId,
    required double totalAmount,
    required String description,
    required DateTime firstDate,
    required int count,
    String? accountId,
    List<String> tags = const [],
  }) async {
    await _repo.addInstallments(
      categoryId: categoryId,
      totalAmount: totalAmount,
      description: description,
      firstDate: firstDate,
      count: count,
      accountId: accountId,
      closingDay: _closingDayFor(accountId),
      tags: tags,
    );
    await _reload();
  }

  Future<void> edit({
    required String id,
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    required TxType type,
    String? accountId,
    List<String> tags = const [],
  }) async {
    await _repo.update(
      id: id,
      categoryId: categoryId,
      amount: amount,
      description: description,
      occurredOn: occurredOn,
      type: type,
      accountId: accountId,
      closingDay: _closingDayFor(accountId),
      tags: tags,
    );
    await _reload();
  }

  /// Rebuilds an installment plan (re-splits the total across the parcels).
  Future<void> replaceInstallmentGroup({
    required String oldGroupId,
    required String? categoryId,
    required double totalAmount,
    required String description,
    required int count,
    String? accountId,
    List<String> tags = const [],
  }) async {
    await _repo.replaceInstallmentGroup(
      oldGroupId: oldGroupId,
      categoryId: categoryId,
      totalAmount: totalAmount,
      description: description,
      count: count,
      accountId: accountId,
      closingDay: _closingDayFor(accountId),
      tags: tags,
    );
    await _reload();
  }

  /// Records a transfer as two linked legs (expense + income).
  Future<void> addTransfer({
    required double amount,
    required DateTime occurredOn,
    required String sourceAccountId,
    required String destAccountId,
    required String sourceDescription,
    required String destDescription,
  }) async {
    await _repo.addTransfer(
      amount: amount,
      occurredOn: occurredOn,
      sourceAccountId: sourceAccountId,
      destAccountId: destAccountId,
      sourceDescription: sourceDescription,
      destDescription: destDescription,
      sourceClosingDay: _closingDayFor(sourceAccountId),
      destClosingDay: _closingDayFor(destAccountId),
    );
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await _reload();
  }

  /// Removes every parcel of an installment group.
  Future<void> removeGroup(String groupId) async {
    await _repo.deleteGroup(groupId);
    await _reload();
  }

  /// Removes both legs of a transfer group.
  Future<void> removeTransferGroup(String groupId) async {
    await _repo.deleteTransferGroup(groupId);
    await _reload();
  }

  /// Silently refetches the list (no loading flash), for other features that
  /// need it refreshed after a side effect — e.g. deleting a category/account
  /// nulls its `*_id` on the server, and those rows must reappear correctly.
  /// Preferred over `ref.invalidate`, which flips to [AsyncLoading] and makes
  /// derived providers momentarily read an empty list (spurious budget alerts).
  Future<void> reloadSilently() => _reload();

  Future<void> _reload() async {
    // Keep the current list visible while refetching (no spinner flash).
    final month = ref.read(selectedMonthProvider);
    state = await AsyncValue.guard(() => _repo.fetchForMonth(MonthRange(month)));
  }
}

/// Free-text search over the transactions list (description + category name).
/// Stored as normalized lowercase; empty string means "no search".
final transactionSearchProvider = NotifierProvider<TransactionSearch, String>(TransactionSearch.new);

class TransactionSearch extends Notifier<String> {
  @override
  String build() {
    ref.watch(authUserIdProvider); // clear the search on account change
    return '';
  }

  void set(String query) => state = query.trim().toLowerCase();
}

/// Type filter for the transactions list (null = all).
final transactionFilterTypeProvider = NotifierProvider<TransactionFilterType, TxType?>(TransactionFilterType.new);

class TransactionFilterType extends Notifier<TxType?> {
  @override
  TxType? build() {
    ref.watch(authUserIdProvider); // clear the filter on account change
    return null;
  }

  void set(TxType? type) => state = type;
}

/// Tag filter for the transactions list (null = no tag filter).
final transactionFilterTagProvider = NotifierProvider<TransactionFilterTag, String?>(TransactionFilterTag.new);

class TransactionFilterTag extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(authUserIdProvider); // clear the filter on account change
    return null;
  }

  void set(String? tag) => state = tag;
}

/// Distinct tags present in the selected month's transactions, sorted.
/// Powers both the filter chip row and the reuse suggestions in the form.
final monthTagsProvider = Provider<List<String>>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? const [];
  final tags = <String>{for (final tx in txs) ...tx.tags};
  return tags.toList()..sort();
});

/// The selected month's transactions after applying the search + type + tag
/// filters. Derived provider so the screen stays free of in-widget filtering.
final filteredTransactionsProvider = Provider<List<Tx>>((ref) {
  final txs = ref.watch(transactionsControllerProvider).asData?.value ?? const [];
  final query = ref.watch(transactionSearchProvider);
  final filterType = ref.watch(transactionFilterTypeProvider);
  final filterTag = ref.watch(transactionFilterTagProvider);
  final lookup = ref.watch(categoryLookupProvider);

  return txs.where((tx) {
    final matchesSearch =
        query.isEmpty ||
        tx.description.toLowerCase().contains(query) ||
        (lookup[tx.categoryId]?.name.toLowerCase().contains(query) ?? false) ||
        tx.tags.any((t) => t.toLowerCase().contains(query));
    final matchesType = filterType == null || tx.type == filterType;
    final matchesTag = filterTag == null || tx.tags.contains(filterTag);
    return matchesSearch && matchesType && matchesTag;
  }).toList();
});
