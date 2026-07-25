/// Role of a user within a company. `owner` created it; `admin` can manage
/// members; `member` can read and record entries.
enum CompanyRole {
  owner,
  admin,
  member;

  static CompanyRole fromName(String? raw) => switch (raw) {
        'owner' => CompanyRole.owner,
        'admin' => CompanyRole.admin,
        _ => CompanyRole.member,
      };

  bool get canManageMembers => this == owner || this == admin;
}

/// A membership row linking a user to a company (mirrors `company_members`).
class CompanyMember {
  const CompanyMember({
    required this.companyId,
    required this.userId,
    this.role = CompanyRole.member,
  });

  final String companyId;
  final String userId;
  final CompanyRole role;

  factory CompanyMember.fromMap(Map<String, dynamic> map) {
    return CompanyMember(
      companyId: map['company_id'] as String,
      userId: map['user_id'] as String,
      role: CompanyRole.fromName(map['role'] as String?),
    );
  }
}

/// A member row enriched with the person's e-mail (from the
/// `company_members_detailed` RPC), so the roster shows who each member is.
class CompanyMemberDetail {
  const CompanyMemberDetail({
    required this.userId,
    required this.role,
    required this.email,
  });

  final String userId;
  final CompanyRole role;
  final String email;

  factory CompanyMemberDetail.fromMap(Map<String, dynamic> map) {
    return CompanyMemberDetail(
      userId: map['user_id'] as String,
      role: CompanyRole.fromName(map['role'] as String?),
      email: (map['email'] as String?) ?? '',
    );
  }
}
