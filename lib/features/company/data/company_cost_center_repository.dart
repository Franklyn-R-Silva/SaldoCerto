// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/offline/offline_entities.dart';
import '../../../core/offline/offline_gateway.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/company_cost_center.dart';

final companyCostCenterRepositoryProvider =
    Provider<CompanyCostCenterRepository>((ref) {
  return CompanyCostCenterRepository(
      ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

/// Reads/writes a company's cost centres through the [OfflineGateway], exactly
/// like company categories. The picker on the entry form has to work offline —
/// otherwise a company with `require_cost_center` on could not record anything
/// without a connection.
///
/// Writes are gated server-side to owner/admin/financeiro by the `cost centers
/// managed by admins` policy (0040); the UI hides the buttons, but the policy is
/// what actually enforces it.
class CompanyCostCenterRepository {
  CompanyCostCenterRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  Future<List<CompanyCostCenter>> fetchForCompany(String companyId) {
    return _gateway.readList(
      entity: kEntityCompanyCostCenters,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('company_cost_centers')
            .select()
            .eq('company_id', companyId)
            .order('name');
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityCompanyCostCenters, _uid);
        return docs.where((d) => d['company_id'] == companyId).toList()
          ..sort((a, b) => ((a['name'] as String?) ?? '')
              .compareTo((b['name'] as String?) ?? ''));
      },
      fromMap: CompanyCostCenter.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  Future<String> add({
    required String companyId,
    required String name,
    String? code,
    CostCenterKind kind = CostCenterKind.department,
    String? parentId,
    double? monthlyBudget,
  }) {
    return _gateway.insert(
      kEntityCompanyCostCenters,
      _uid,
      CompanyCostCenter.insertMap(
        companyId: companyId,
        name: name,
        code: code,
        kind: kind,
        parentId: parentId,
        monthlyBudget: monthlyBudget,
      ),
    );
  }

  /// Nulls are meaningful here: clearing the code or the budget has to persist
  /// as NULL rather than being skipped.
  Future<void> update({
    required String id,
    required String name,
    String? code,
    CostCenterKind kind = CostCenterKind.department,
    double? monthlyBudget,
    bool active = true,
  }) {
    return _gateway.update(
      kEntityCompanyCostCenters,
      _uid,
      id,
      {
        'name': name,
        'code': CompanyCostCenter.normalizeCode(code),
        'kind': kind.name,
        'monthly_budget': monthlyBudget,
        'active': active,
      },
    );
  }

  /// Deleting a centre keeps the entries booked against it — the FK is
  /// `on delete set null`, so history survives with no allocation. Prefer
  /// deactivating via [update] so past reports stay meaningful.
  Future<void> delete(String id) =>
      _gateway.delete(kEntityCompanyCostCenters, id);
}
