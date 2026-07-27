// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/budget/data/category_repository.dart';
import 'package:saldocerto/features/budget/domain/models/budget_method.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart';

/// Loads and mutates the user's budget categories.
final categoriesControllerProvider = AsyncNotifierProvider<CategoriesController, List<Category>>(
  CategoriesController.new,
);

class CategoriesController extends AsyncNotifier<List<Category>> {
  CategoryRepository get _repo => ref.read(categoryRepositoryProvider);

  @override
  Future<List<Category>> build() {
    ref.watch(authUserIdProvider); // refetch on account change
    return _repo.fetchAll();
  }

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
    // NULL); refresh silently so in-memory rows drop the dangling category_id
    // without a loading flash (which would fire spurious budget alerts).
    await ref.read(transactionsControllerProvider.notifier).reloadSilently();
  }

  /// Pre-classifies unclassified categories into 50/30/20 buckets by icon
  /// heuristic (used when a user turns the method on). Leaves already-classified
  /// categories untouched; the user can adjust any category afterwards.
  Future<void> assignBucketsByHeuristic() async {
    final cats = state.asData?.value ?? const <Category>[];
    for (final c in cats.where((c) => c.bucket == null)) {
      await _repo.update(c.copyWith(bucket: bucketForIcon(c.iconKey)));
    }
    await _reload();
  }

  /// Fills a suggested monthly limit into every category that has none, spreading
  /// the salary (per 50/30/20 bucket when the method is on). Only touches empty
  /// categories — user-set limits are preserved. Returns how many changed.
  Future<int> applySuggestedLimits() async {
    final profile = ref.read(profileProvider).asData?.value;
    final salary = profile?.monthlySalary ?? 0;
    final cats = state.asData?.value ?? const <Category>[];
    final suggestions = suggestCategoryLimits(
      salary: salary,
      uses503020: profile?.uses503020 ?? false,
      categories: cats,
    );
    if (suggestions.isEmpty) return 0;
    for (final c in cats) {
      final limit = suggestions[c.id];
      if (limit == null) continue;
      await _repo.update(c.copyWith(monthlyLimit: limit));
    }
    await _reload();
    return suggestions.length;
  }

  Future<void> _reload() async {
    // Keep the current list visible while refetching (no spinner flash).
    state = await AsyncValue.guard(_repo.fetchAll);
  }
}

/// Fast id -> Category lookup for rendering names/icons on transaction rows.
final categoryLookupProvider = Provider<Map<String, Category>>((ref) {
  final categories = ref.watch(categoriesControllerProvider).asData?.value ?? const [];
  return {for (final c in categories) c.id: c};
});
