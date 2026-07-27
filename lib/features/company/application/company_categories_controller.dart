// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/session/app_context.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/company/data/company_category_repository.dart';
import 'package:saldocerto/features/company/domain/models/company_category.dart';

/// Categories of the active company. Re-keyed on both the account and the active
/// context so it never mixes personal ↔ company or company A ↔ company B.
final companyCategoriesControllerProvider = AsyncNotifierProvider<CompanyCategoriesController, List<CompanyCategory>>(
  CompanyCategoriesController.new,
);

class CompanyCategoriesController extends AsyncNotifier<List<CompanyCategory>> {
  CompanyCategoryRepository get _repo => ref.read(companyCategoryRepositoryProvider);

  String? get _companyId => ref.read(activeContextProvider).companyId;

  @override
  Future<List<CompanyCategory>> build() {
    ref.watch(authUserIdProvider);
    final companyId = ref.watch(activeContextProvider).companyId;
    if (companyId == null) return Future.value(const []);
    return _repo.fetchForCompany(companyId);
  }

  Future<void> add({required String name, double? monthlyLimit}) async {
    final companyId = _companyId;
    if (companyId == null) return;
    await _repo.add(companyId: companyId, name: name, monthlyLimit: monthlyLimit);
    await _reload();
  }

  Future<void> editCategory({required String id, required String name, double? monthlyLimit}) async {
    await _repo.update(id: id, name: name, monthlyLimit: monthlyLimit);
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    await _reload();
  }

  Future<void> _reload() async {
    final companyId = _companyId;
    if (companyId == null) return;
    state = await AsyncValue.guard(() => _repo.fetchForCompany(companyId));
  }
}

/// Id → category for the active company, so lists resolve a category name/color
/// without scanning.
final companyCategoryLookupProvider = Provider<Map<String, CompanyCategory>>((ref) {
  final cats = ref.watch(companyCategoriesControllerProvider).asData?.value ?? const [];
  return {for (final c in cats) c.id: c};
});
