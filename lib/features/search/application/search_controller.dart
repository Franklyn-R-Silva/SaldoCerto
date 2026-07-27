// Flutter imports:
import 'package:flutter/foundation.dart';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';
import 'package:saldocerto/features/transactions/data/transaction_repository.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

class SearchFilterState {
  const SearchFilterState({this.query = '', this.type, this.accountId, this.categoryId});

  final String query;
  final TxType? type;
  final String? accountId;
  final String? categoryId;

  SearchFilterState copyWith({
    String? query,
    TxType? Function()? type,
    String? Function()? accountId,
    String? Function()? categoryId,
  }) {
    return SearchFilterState(
      query: query ?? this.query,
      type: type != null ? type() : this.type,
      accountId: accountId != null ? accountId() : this.accountId,
      categoryId: categoryId != null ? categoryId() : this.categoryId,
    );
  }
}

final searchFilterProvider = NotifierProvider<SearchFilterNotifier, SearchFilterState>(SearchFilterNotifier.new);

class SearchFilterNotifier extends Notifier<SearchFilterState> {
  @override
  SearchFilterState build() {
    ref.watch(authUserIdProvider); // reset search filters on account change
    return const SearchFilterState();
  }

  void setQuery(String q) => state = state.copyWith(query: q);
  void setType(TxType? t) => state = state.copyWith(type: () => t);
  void setAccount(String? a) => state = state.copyWith(accountId: () => a);
  void setCategory(String? c) => state = state.copyWith(categoryId: () => c);
  void reset() => state = const SearchFilterState();
}

final searchResultsProvider = AsyncNotifierProvider<SearchResultsNotifier, List<Tx>>(SearchResultsNotifier.new);

class SearchResultsNotifier extends AsyncNotifier<List<Tx>> {
  @override
  Future<List<Tx>> build() async {
    // Re-fetch or re-filter whenever filter or transactions change
    ref.watch(transactionsControllerProvider);
    final filter = ref.watch(searchFilterProvider);

    final repo = ref.read(transactionRepositoryProvider);
    final all = await repo.fetchAll(limit: 300);

    return all.where((tx) => searchMatches(filter, tx)).toList();
  }
}

/// Whether [tx] passes the active [filter]. A `null` facet (type/account/
/// category) matches anything; the query matches the description OR the amount
/// formatted with two decimals. Extracted from the notifier so it can be
/// unit-tested without Riverpod.
@visibleForTesting
bool searchMatches(SearchFilterState filter, Tx tx) {
  if (filter.type != null && tx.type != filter.type) return false;
  if (filter.accountId != null && tx.accountId != filter.accountId) {
    return false;
  }
  if (filter.categoryId != null && tx.categoryId != filter.categoryId) {
    return false;
  }
  if (filter.query.isNotEmpty) {
    final q = filter.query.toLowerCase();
    final descMatches = tx.description.toLowerCase().contains(q);
    final amountMatches = tx.amount.toStringAsFixed(2).contains(q);
    if (!descMatches && !amountMatches) return false;
  }
  return true;
}
