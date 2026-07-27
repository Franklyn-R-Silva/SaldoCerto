// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/offline/offline_entities.dart';
import '../../../core/offline/offline_gateway.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/company_category.dart';

final companyCategoryRepositoryProvider =
    Provider<CompanyCategoryRepository>((ref) {
  return CompanyCategoryRepository(
      ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

/// Reads/writes a company's categories through the [OfflineGateway] (mirror
/// fallback offline, queued writes). Reads filter the mirror by `company_id`.
class CompanyCategoryRepository {
  CompanyCategoryRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  Future<List<CompanyCategory>> fetchForCompany(String companyId) {
    return _gateway.readList(
      entity: kEntityCompanyCategories,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('company_categories')
            .select()
            .eq('company_id', companyId)
            .order('name');
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityCompanyCategories, _uid);
        return docs.where((d) => d['company_id'] == companyId).toList()
          ..sort((a, b) =>
              ((a['name'] as String?) ?? '').compareTo((b['name'] as String?) ?? ''));
      },
      fromMap: CompanyCategory.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  Future<String> add({
    required String companyId,
    required String name,
    double? monthlyLimit,
  }) {
    return _gateway.insert(
      kEntityCompanyCategories,
      _uid,
      CompanyCategory.insertMap(
        companyId: companyId,
        name: name,
        monthlyLimit: monthlyLimit,
      ),
    );
  }

  /// Updates a category's name and monthly limit. A null [monthlyLimit] clears
  /// the limit (persisted as NULL).
  Future<void> update({
    required String id,
    required String name,
    double? monthlyLimit,
  }) {
    return _gateway.update(
      kEntityCompanyCategories,
      _uid,
      id,
      {'name': name, 'monthly_limit': monthlyLimit},
    );
  }

  Future<void> delete(String id) =>
      _gateway.delete(kEntityCompanyCategories, id);
}
