// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/supabase/supabase_providers.dart';
import '../domain/company_tax_rate.dart';

final companyTaxRateRepositoryProvider =
    Provider<CompanyTaxRateRepository>((ref) {
  return CompanyTaxRateRepository(ref.watch(supabaseClientProvider));
});

/// Reads the reference tax-rate estimates. Global read-only reference data, so
/// it hits Supabase directly. If migration 0035 has not been applied yet the
/// table is missing — that degrades to an empty list (callers then use the
/// built-in [kFallbackTaxRates]) instead of erroring.
class CompanyTaxRateRepository {
  CompanyTaxRateRepository(this._client);

  final SupabaseClient _client;

  Future<List<CompanyTaxRate>> fetchActive() async {
    try {
      final rows = await _client
          .from('company_tax_rates')
          .select()
          .eq('active', true);
      return rows
          .cast<Map<String, dynamic>>()
          .map(CompanyTaxRate.fromMap)
          .toList();
    } on PostgrestException {
      // Table absent (0035 not applied) or unreadable → fall back silently.
      return const [];
    }
  }
}
