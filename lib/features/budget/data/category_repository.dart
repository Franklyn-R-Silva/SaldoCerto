// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/category.dart';

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return CategoryRepository(ref.watch(supabaseClientProvider));
});

class CategoryRepository {
  CategoryRepository(this._client);

  final SupabaseClient _client;
  String get _uid => _client.auth.currentUser!.id;

  Future<List<Category>> fetchAll() async {
    try {
      final rows = await _client
          .from('categories')
          .select()
          .eq('user_id', _uid)
          .order('created_at');
      return rows.map(Category.fromMap).toList();
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> create(Category category) async {
    try {
      await _client.from('categories').insert(category.toInsert(_uid));
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> update(Category category) async {
    try {
      await _client
          .from('categories')
          .update(category.toUpdate())
          .eq('id', category.id);
    } catch (e) {
      throw mapError(e);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('categories').delete().eq('id', id);
    } catch (e) {
      throw mapError(e);
    }
  }

  /// Bulk insert used during onboarding for starter categories.
  Future<void> createMany(List<Category> categories) async {
    if (categories.isEmpty) return;
    try {
      await _client
          .from('categories')
          .insert(categories.map((c) => c.toInsert(_uid)).toList());
    } catch (e) {
      throw mapError(e);
    }
  }
}
