// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/offline/offline_entities.dart';
import '../../../core/offline/offline_gateway.dart';
import '../../../core/offline/offline_sort.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(
      ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

/// The account's dedicated savings category (bucket = savings + savings icon),
/// or null when none exists yet. Pure so the selection rule is unit-testable.
Category? findSavingsCategory(List<Category> categories) {
  for (final c in categories) {
    if (c.bucket == CategoryBucket.savings && c.iconKey == 'savings') return c;
  }
  return null;
}

class CategoryRepository {
  CategoryRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  Future<List<Category>> fetchAll() {
    return _gateway.readList(
      entity: kEntityCategories,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('categories')
            .select()
            .eq('user_id', _uid)
            .order('created_at');
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityCategories, _uid);
        docs.sort(byCreatedAtAsc);
        return docs;
      },
      fromMap: Category.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  Future<void> create(Category category) =>
      _gateway.insert(kEntityCategories, _uid, category.toInsert(_uid));

  /// The id of the account's savings category, creating one named [name] if it
  /// doesn't exist yet. Goal deposits attribute to it so the money lands in the
  /// 50/30/20 savings bucket instead of vanishing as an uncategorized expense.
  Future<String> ensureSavingsCategoryId(String name) async {
    final existing = findSavingsCategory(await fetchAll());
    if (existing != null) return existing.id;
    final category = Category(
      id: '',
      name: name,
      colorValue: 0xFFDB2777, // pink — matches the onboarding savings starter
      iconKey: 'savings',
      monthlyLimit: 0,
      bucket: CategoryBucket.savings,
    );
    return _gateway.insert(kEntityCategories, _uid, category.toInsert(_uid));
  }

  Future<void> update(Category category) => _gateway.update(
      kEntityCategories, _uid, category.id, category.toUpdate());

  Future<void> delete(String id) => _gateway.delete(kEntityCategories, id);

  /// Bulk insert used during onboarding for starter categories.
  Future<void> createMany(List<Category> categories) async {
    if (categories.isEmpty) return;
    await _gateway.insertMany(
      kEntityCategories,
      _uid,
      categories.map((c) => c.toInsert(_uid)).toList(),
    );
  }
}
