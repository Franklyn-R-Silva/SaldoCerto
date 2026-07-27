/// Role of a user within a company (mirrors the `role` check on
/// `company_members`, migration 0040).
///
/// The stored value for a rank-and-file employee stays `'member'` — only the
/// pt-BR label is "Colaborador". Renaming it would mean migrating every
/// existing row for no gain.
///
/// Every getter here is a UI affordance only. The database is the authority:
/// `can_see_company_tx`, `can_approve_company_tx` and the RLS policies decide
/// what actually happens, so a stale client cannot grant itself anything.
enum CompanyRole {
  owner,
  admin,
  financeiro,
  gestor,
  member;

  static CompanyRole fromName(String? raw) => switch (raw) {
        'owner' => CompanyRole.owner,
        'admin' => CompanyRole.admin,
        'financeiro' => CompanyRole.financeiro,
        'gestor' => CompanyRole.gestor,
        _ => CompanyRole.member,
      };

  bool get canManageMembers => this == owner || this == admin;

  /// Mirrors the `cost centers managed by admins` policy (0040).
  bool get canManageCostCenters =>
      this == owner || this == admin || this == financeiro;

  /// Mirrors `company_expense_mark_paid` (0041).
  bool get canMarkPaid => this == owner || this == admin || this == financeiro;

  /// Whether the role can approve at all. Whether it can approve a *specific*
  /// expense also depends on the reporting line and the spending limit — that
  /// check lives in `can_approve_company_tx`, never here.
  bool get canApprove => this != member;

  /// Roles that see the whole ledger even in `hierarchy` mode.
  bool get seesAllEntries =>
      this == owner || this == admin || this == financeiro;
}

/// A membership row linking a user to a company (mirrors `company_members`).
class CompanyMember {
  const CompanyMember({
    required this.companyId,
    required this.userId,
    this.role = CompanyRole.member,
    this.managerId,
    this.costCenterId,
    this.approvalLimit,
  });

  final String companyId;
  final String userId;
  final CompanyRole role;

  /// Who approves this member's expenses (migration 0040). Null means the
  /// request falls through to owner/admin.
  final String? managerId;

  /// The member's home cost centre — pre-selected on new entries, and the
  /// scope a `gestor` can see.
  final String? costCenterId;

  /// Largest amount this member may approve. Null means no ceiling.
  final double? approvalLimit;

  factory CompanyMember.fromMap(Map<String, dynamic> map) {
    return CompanyMember(
      companyId: map['company_id'] as String,
      userId: map['user_id'] as String,
      role: CompanyRole.fromName(map['role'] as String?),
      managerId: map['manager_id'] as String?,
      costCenterId: map['cost_center_id'] as String?,
      approvalLimit: (map['approval_limit'] as num?)?.toDouble(),
    );
  }

  /// Patch for the roster editor. Every field is written, including nulls:
  /// clearing a manager or a spending limit has to be expressible.
  static Map<String, dynamic> updateMap({
    required CompanyRole role,
    String? managerId,
    String? costCenterId,
    double? approvalLimit,
  }) {
    return {
      'role': role.name,
      'manager_id': managerId,
      'cost_center_id': costCenterId,
      'approval_limit': approvalLimit,
    };
  }
}

/// A roster row enriched with the person's e-mail so the members screen can
/// show who each user is.
///
/// The e-mail comes from the `company_members_detailed` RPC, which is optional
/// (migration 0032 adds it, 0033 removes it) — hence it degrades to ''. All the
/// other fields come from [member], read straight off `company_members`.
class CompanyMemberDetail {
  const CompanyMemberDetail({required this.member, this.email = ''});

  final CompanyMember member;
  final String email;

  String get userId => member.userId;
  CompanyRole get role => member.role;
  String? get managerId => member.managerId;
  String? get costCenterId => member.costCenterId;
  double? get approvalLimit => member.approvalLimit;
}
