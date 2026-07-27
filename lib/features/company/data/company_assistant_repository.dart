// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/supabase/supabase_providers.dart';

final companyAssistantRepositoryProvider = Provider<CompanyAssistantRepository>(
    (ref) => CompanyAssistantRepository(ref.watch(supabaseClientProvider)));

/// Talks to the `ask-company` Edge Function (the company MSLR assistant). All
/// the maths happen server-side under the company's RLS; this repo only ships
/// the question + the target month and unwraps the formatted pt-BR answer,
/// mapping low-level errors to a [Failure] like the other repos.
class CompanyAssistantRepository {
  CompanyAssistantRepository(this._client);

  final SupabaseClient _client;

  Future<String> ask({
    required String companyId,
    required String question,
    DateTime? month,
  }) async {
    try {
      final res = await _client.functions.invoke('ask-company', body: {
        'companyId': companyId,
        'question': question,
        if (month != null) 'month': _isoMonth(month),
      });
      final data = (res.data as Map?)?.cast<String, dynamic>() ?? const {};
      return (data['answer'] as String?)?.trim() ?? '';
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// The first day of [m]'s month as an ISO date, matching the RPCs' month axis.
  String _isoMonth(DateTime m) =>
      '${m.year.toString().padLeft(4, '0')}-${m.month.toString().padLeft(2, '0')}-01';
}
