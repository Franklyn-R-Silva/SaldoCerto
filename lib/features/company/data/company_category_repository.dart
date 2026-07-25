// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/company_category.dart';

final companyCategoryRepositoryProvider =
    Provider<CompanyCategoryRepository>((ref) {
  return CompanyCategoryRepository(ref.watch(supabaseClientProvider));
});

/// Reads/writes a company's categories. Scoped by `company_id`; RLS enforces
/// membership server-side. Online-only.
class CompanyCategoryRepository {
  CompanyCategoryRepository(this._client);

  final SupabaseClient _client;

  Future<List<CompanyCategory>> fetchForCompany(String companyId) async {
    try {
      final rows = await _client
          .from('company_categories')
          .select()
          .eq('company_id', companyId)
          .order('name');
      return rows
          .cast<Map<String, dynamic>>()
          .map(CompanyCategory.fromMap)
          .toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<String> add({
    required String companyId,
    required String name,
    double? monthlyLimit,
  }) async {
    try {
      final row = await _client
          .from('company_categories')
          .insert(CompanyCategory.insertMap(
            companyId: companyId,
            name: name,
            monthlyLimit: monthlyLimit,
          ))
          .select('id')
          .single();
      return row['id'] as String;
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  Future<void> delete(String id) async {
    try {
      await _client.from('company_categories').delete().eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}
