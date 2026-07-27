// Dart imports:
import 'dart:typed_data';

// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

// Project imports:
import '../../../core/error/error_mapper.dart';
import '../../../core/logging/app_logger.dart';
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

  /// Updates [id]'s cadastro (name, CNPJ, CNAE, tax regime, contact). RLS on
  /// `companies` allows only the owner/admin to write; other members get a
  /// [Failure]. The company list is mirrored offline, so callers should
  /// invalidate `myCompaniesProvider` afterwards to refresh it.
  Future<void> updateCompany({
    required String id,
    required String name,
    String? cnpj,
    String? cnae,
    TaxRegime taxRegime = TaxRegime.none,
    String? email,
    String? phone,
    CompanyAccessMode accessMode = CompanyAccessMode.flat,
    bool requireCostCenter = false,
  }) async {
    try {
      await _client.from('companies').update({
        'name': name,
        'cnpj': _orNull(cnpj),
        'cnae': _orNull(cnae),
        'tax_regime': taxRegime.name,
        'email': _orNull(email),
        'phone': _orNull(phone),
        'access_mode': accessMode.name,
        'require_cost_center': requireCostCenter,
      }).eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Empty text means "no value" in these optional columns — never an empty
  /// string, so `is null` checks and the UI fallbacks behave consistently.
  static String? _orNull(String? v) =>
      (v == null || v.trim().isEmpty) ? null : v.trim();

  // --- Logo -----------------------------------------------------------------

  static const _logoBucket = 'company-logos';

  /// Uploads [bytes] as the logo of [companyId] and returns its public URL.
  ///
  /// The path is `{companyId}/{uuid}.{extension}` — the folder is what the
  /// storage policy checks (migration 0039, owner/admin only) and the random
  /// file name means a replaced logo gets a NEW url, so no client keeps showing
  /// the previous image from cache. Callers persist the url via [setLogo].
  Future<String> uploadLogo({
    required String companyId,
    required Uint8List bytes,
    String extension = 'jpg',
  }) async {
    try {
      final path = '$companyId/${const Uuid().v4()}.$extension';
      await _client.storage.from(_logoBucket).uploadBinary(
            path,
            bytes,
            fileOptions: FileOptions(contentType: _mimeFor(extension)),
          );
      return _client.storage.from(_logoBucket).getPublicUrl(path);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  static String _mimeFor(String extension) => switch (extension.toLowerCase()) {
        'png' => 'image/png',
        'webp' => 'image/webp',
        _ => 'image/jpeg',
      };

  /// Sets the company's visual identity. The three columns are written together
  /// and nulls are meaningful: picking a preset clears any uploaded photo, and
  /// uploading a photo clears the preset, so the two can never disagree.
  Future<void> setLogo({
    required String id,
    String? logoUrl,
    String? logoIcon,
    int? logoColor,
  }) async {
    try {
      await _client.from('companies').update({
        'logo_url': logoUrl,
        'logo_icon': logoIcon,
        'logo_color': logoColor,
      }).eq('id', id);
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Best-effort removal of a previously uploaded logo object, given its public
  /// [url]. Failure is swallowed on purpose: the row already points at the new
  /// logo, so a leftover object in the bucket must not surface as an error the
  /// user has to act on.
  Future<void> deleteLogoObject(String? url) async {
    final path = _pathFromPublicUrl(url);
    if (path == null) return;
    try {
      await _client.storage.from(_logoBucket).remove([path]);
    } catch (e) {
      log.w('Logo antigo não removido do bucket: $e');
    }
  }

  /// `.../object/public/company-logos/<companyId>/<file>` -> `<companyId>/<file>`,
  /// or null when [url] is empty or not one of our bucket urls.
  static String? _pathFromPublicUrl(String? url) {
    if (url == null || url.isEmpty) return null;
    const marker = '/$_logoBucket/';
    final at = url.indexOf(marker);
    if (at < 0) return null;
    final path = Uri.parse(url.substring(at + marker.length)).path;
    return path.isEmpty ? null : path;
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

  /// The roster of [companyId] enriched with each member's e-mail.
  ///
  /// `company_members` is the source of truth for role, reporting line, cost
  /// centre and spending limit; the `company_members_detailed` RPC only adds
  /// the e-mail and is optional (migration 0032 creates it, 0033 removes it),
  /// so a missing RPC costs the e-mail column and nothing else.
  Future<List<CompanyMemberDetail>> fetchMembersDetailed(
      String companyId) async {
    final members = await fetchMembers(companyId);
    final emails = await _memberEmails(companyId);
    return [
      for (final m in members)
        CompanyMemberDetail(member: m, email: emails[m.userId] ?? ''),
    ];
  }

  /// user id -> e-mail, or an empty map when the identity RPC is not installed.
  Future<Map<String, String>> _memberEmails(String companyId) async {
    try {
      final rows = await _client
          .rpc<dynamic>('company_members_detailed', params: {'cid': companyId});
      return {
        for (final row in (rows as List).cast<Map<String, dynamic>>())
          if (row['user_id'] is String)
            row['user_id'] as String: (row['email'] as String?) ?? '',
      };
    } on PostgrestException {
      return const {};
    } catch (e, s) {
      throw mapError(e, s);
    }
  }

  /// Updates a member's role, reporting line, cost centre and spending limit.
  ///
  /// The `members updated by admins` policy (0040) is what actually authorises
  /// this, and it refuses any row whose role is `owner` — so the owner cannot be
  /// demoted and nobody can promote themselves to owner.
  Future<void> updateMember({
    required String companyId,
    required String userId,
    required CompanyRole role,
    String? managerId,
    String? costCenterId,
    double? approvalLimit,
  }) async {
    try {
      await _client
          .from('company_members')
          .update(CompanyMember.updateMap(
            role: role,
            managerId: managerId,
            costCenterId: costCenterId,
            approvalLimit: approvalLimit,
          ))
          .eq('company_id', companyId)
          .eq('user_id', userId);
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
