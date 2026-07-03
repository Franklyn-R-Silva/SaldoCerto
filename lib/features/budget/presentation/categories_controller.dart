// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import '../../transactions/presentation/transactions_controller.dart';
import '../data/category_repository.dart';
import '../domain/category.dart';

/// Loads and mutates the user's budget categories.
final categoriesControllerProvider =
    AsyncNotifierProvider<CategoriesController, List<Category>>(
        CategoriesController.new);

class CategoriesController extends AsyncNotifier<List<Category>> {
  CategoryRepository get _repo => ref.read(categoryRepositoryProvider);

  @override
  Future<List<Category>> build() => _repo.fetchAll();

  Future<void> add(Category category) async {
    await _repo.create(category);
    await _reload();
  }

  Future<void> edit(Category category) async {
    await _repo.update(category);
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await _reload();
    // Transactions had this category set to null server-side (ON DELETE SET
    // NULL); refresh so in-memory rows don't keep a dangling category_id.
    ref.invalidate(transactionsControllerProvider);
  }

  Future<void> _reload() async {
    // Keep the current list visible while refetching (no spinner flash).
    state = await AsyncValue.guard(_repo.fetchAll);
  }
}

/// Fast id -> Category lookup for rendering names/icons on transaction rows.
final categoryLookupProvider = Provider<Map<String, Category>>((ref) {
  final categories =
      ref.watch(categoriesControllerProvider).asData?.value ?? const [];
  return {for (final c in categories) c.id: c};
});
