// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/offline/offline_entities.dart';
import '../../../core/offline/offline_gateway.dart';
import '../../../core/supabase/supabase_providers.dart';
import '../domain/company.dart';
import '../domain/company_member.dart';

final companyRepositoryProvider = Provider<CompanyRepository>((ref) {
  return CompanyRepository(
      ref.watch(offlineGatewayProvider), ref.watch(supabaseClientProvider));
});

/// Reads/writes companies and their membership. The company LIST is mirrored
/// offline via the [OfflineGateway] so the app can resolve the active company
/// without a network; the write actions (create/invite/leave) and the member
/// roster stay online-only and hit Supabase directly, translating errors into a
/// [Failure] via [mapError].
class CompanyRepository {
  CompanyRepository(this._gateway, this._client);

  final OfflineGateway _gateway;
  final SupabaseClient _client;
  String get _uid => requireUserId(_client);

  /// Every company the signed-in user is a member of (RLS scopes it), by name.
  /// Served from the local mirror when offline.
  Future<List<Company>> fetchMyCompanies() {
    return _gateway.readList(
      entity: kEntityCompanies,
      userId: _uid,
      remote: () async {
        final rows = await _client
            .from('companies')
            .select()
            .order('created_at', ascending: true);
        return rows.cast<Map<String, dynamic>>();
      },
      cached: () async {
        final docs = await _gateway.cachedDocs(kEntityCompanies, _uid);
        return docs
          ..sort((a, b) => ((a['created_at'] as String?) ?? '')
              .compareTo((b['created_at'] as String?) ?? ''));
      },
      fromMap: Company.fromMap,
      idOf: (d) => d['id'] as String,
    );
  }

  /// Creates a company owned by the signed-in user. A DB trigger inserts the
  /// owner's `company_members` row. Returns the new company's id.
  Future<String> createCompany({
    required String name,
    String? cnpj,
    TaxRegime taxRegime = TaxRegime.none,
  }) async {
    try {
      final row = await _client
          .from('companies')
          .insert(Company.insertMap(
            ownerId: _uid,
            name: name,
            cnpj: cnpj,
            taxRegime: taxRegime,
          ))
          .select('id')
          .single();
      return row['id'] as String;
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Updates [id]'s cadastro (name, CNPJ, CNAE, tax regime). RLS on `companies`
  /// allows only the owner/admin to write; other members get a [Failure]. The
  /// company list is mirrored offline, so callers should invalidate
  /// `myCompaniesProvider` afterwards to refresh it.
  Future<void> updateCompany({
    required String id,
    required String name,
    String? cnpj,
    String? cnae,
    TaxRegime taxRegime = TaxRegime.none,
  }) async {
    try {
      await _client.from('companies').update({
        'name': name,
        'cnpj': (cnpj == null || cnpj.isEmpty) ? null : cnpj,
        'cnae': (cnae == null || cnae.isEmpty) ? null : cnae,
        'tax_regime': taxRegime.name,
      }).eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// The membership roster of [companyId] (RLS: only members can read it).
  Future<List<CompanyMember>> fetchMembers(String companyId) async {
    try {
      final rows = await _client
          .from('company_members')
          .select()
          .eq('company_id', companyId);
      return rows
          .cast<Map<String, dynamic>>()
          .map(CompanyMember.fromMap)
          .toList();
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// The roster of [companyId] enriched with each member's e-mail (RPC; only
  /// callable by a member of the company).
  Future<List<CompanyMemberDetail>> fetchMembersDetailed(
      String companyId) async {
    try {
      final rows = await _client
          .rpc<dynamic>('company_members_detailed', params: {'cid': companyId});
      return (rows as List)
          .cast<Map<String, dynamic>>()
          .map(CompanyMemberDetail.fromMap)
          .toList();
    } on PostgrestException {
      // The identity RPC may be absent (migration 0032 not applied, or reverted
      // by 0033). Degrade gracefully to a role-only roster instead of erroring.
      final members = await fetchMembers(companyId);
      return [
        for (final m in members)
          CompanyMemberDetail(userId: m.userId, role: m.role, email: ''),
      ];
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// The signed-in user's role in [companyId], or null if not a member.
  Future<CompanyRole?> myRole(String companyId) async {
    try {
      final row = await _client
          .from('company_members')
          .select('role')
          .eq('company_id', companyId)
          .eq('user_id', _uid)
          .maybeSingle();
      if (row == null) return null;
      return CompanyRole.fromName(row['role'] as String?);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Generates an invite code for [companyId] with [role] (owner/admin only).
  Future<String> createInvite(String companyId, CompanyRole role) async {
    try {
      final code = await _client.rpc<dynamic>('create_company_invite', params: {
        'cid': companyId,
        'invite_role': role == CompanyRole.admin ? 'admin' : 'member',
      });
      return code as String;
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Invites [email] to [companyId] via the `company-invite-email` Edge
  /// Function (which generates the code server-side and e-mails it). Returns the
  /// code and whether the e-mail actually went out — the app falls back to
  /// showing the code when [emailSent] is false (function not deployed / no
  /// e-mail provider configured).
  Future<({String code, bool emailSent})> inviteByEmail(
      String companyId, String email, CompanyRole role) async {
    try {
      final res = await _client.functions.invoke('company-invite-email', body: {
        'companyId': companyId,
        'email': email,
        'role': role == CompanyRole.admin ? 'admin' : 'member',
      });
      final data = (res.data as Map).cast<String, dynamic>();
      return (
        code: data['code'] as String,
        emailSent: (data['emailSent'] as bool?) ?? false,
      );
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Redeems an invite [code], joining its company. Returns the company id.
  Future<String> redeemInvite(String code) async {
    try {
      final companyId = await _client
          .rpc<dynamic>('redeem_company_invite', params: {'invite_code': code});
      return companyId as String;
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Leaves [companyId] (any member except the owner).
  Future<void> leaveCompany(String companyId) async {
    try {
      await _client.rpc<dynamic>('leave_company', params: {'cid': companyId});
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Archives [companyId] (soft delete). Only the owner may do it (enforced by
  /// the `archive_company` RPC). The company then disappears from every member's
  /// list via RLS, but the rows stay in the database. Callers should invalidate
  /// `myCompaniesProvider` and switch back to personal mode afterwards.
  Future<void> archiveCompany(String companyId) async {
    try {
      await _client.rpc<dynamic>('archive_company', params: {'cid': companyId});
    } catch (e, s) {
      throw mapError(e, s);
    }
  }
}
