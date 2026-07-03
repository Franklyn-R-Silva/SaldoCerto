// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../transactions/presentation/transactions_controller.dart';
import '../data/accounts_repository.dart';
import '../domain/account.dart';

final accountsControllerProvider =
    AsyncNotifierProvider<AccountsController, List<Account>>(
        AccountsController.new);

class AccountsController extends AsyncNotifier<List<Account>> {
  AccountsRepository get _repo => ref.read(accountsRepositoryProvider);

  @override
  Future<List<Account>> build() => _repo.fetchAll();

  Future<void> add(Account account) async {
    await _repo.create(account);
    await _reload();
  }

  Future<void> edit(Account account) async {
    await _repo.update(account);
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await _reload();
    // Transactions had this account set to null server-side (ON DELETE SET
    // NULL); refresh so in-memory rows don't keep a dangling account_id.
    ref.invalidate(transactionsControllerProvider);
  }

  Future<void> _reload() async {
    // Keep the current list visible while refetching (no spinner flash).
    state = await AsyncValue.guard(_repo.fetchAll);
  }
}

/// Fast id -> Account lookup for labeling transactions.
final accountLookupProvider = Provider<Map<String, Account>>((ref) {
  final accounts = ref.watch(accountsControllerProvider).asData?.value ?? const [];
  return {for (final a in accounts) a.id: a};
});
