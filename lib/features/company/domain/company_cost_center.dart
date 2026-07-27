/// Whether a cost centre is a standing department or a finite project.
/// Persisted as its [name] (migration 0040).
enum CostCenterKind {
  department,
  project;

  static CostCenterKind fromName(String? raw) =>
      raw == 'project' ? CostCenterKind.project : CostCenterKind.department;
}

/// A department or project an entry can be booked against (mirrors
/// `company_cost_centers`). [parentId] allows a shallow tree such as
/// "Comercial > Vendas SP"; [code] is the accountant's chart-of-accounts code
/// and is unique within the company when present.
class CompanyCostCenter {
  const CompanyCostCenter({
    required this.id,
    required this.companyId,
    required this.name,
    this.parentId,
    this.code,
    this.kind = CostCenterKind.department,
    this.monthlyBudget,
    this.active = true,
  });

  final String id;
  final String companyId;
  final String name;
  final String? parentId;
  final String? code;
  final CostCenterKind kind;
  final double? monthlyBudget;

  /// Inactive centres stay on old entries (history must not change) but are
  /// hidden from the picker on new ones.
  final bool active;

  /// "1010 — Comercial" when a code exists, otherwise just the name.
  String get label => (code?.isNotEmpty ?? false) ? '$code — $name' : name;

  factory CompanyCostCenter.fromMap(Map<String, dynamic> map) {
    return CompanyCostCenter(
      id: map['id'] as String,
      companyId: map['company_id'] as String,
      name: (map['name'] as String?) ?? '',
      parentId: map['parent_id'] as String?,
      code: map['code'] as String?,
      kind: CostCenterKind.fromName(map['kind'] as String?),
      monthlyBudget: (map['monthly_budget'] as num?)?.toDouble(),
      active: (map['active'] as bool?) ?? true,
    );
  }

  /// An empty code is stored as NULL: blank strings would collide with each
  /// other under the partial unique index on (company_id, code).
  static String? normalizeCode(String? code) {
    final trimmed = code?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static Map<String, dynamic> insertMap({
    required String companyId,
    required String name,
    String? parentId,
    String? code,
    CostCenterKind kind = CostCenterKind.department,
    double? monthlyBudget,
  }) {
    return {
      'company_id': companyId,
      'name': name,
      'parent_id': ?parentId,
      'code': ?normalizeCode(code),
      'kind': kind.name,
      'monthly_budget': ?monthlyBudget,
    };
  }

  CompanyCostCenter copyWith({
    String? name,
    String? parentId,
    String? code,
    CostCenterKind? kind,
    double? monthlyBudget,
    bool? active,
  }) {
    return CompanyCostCenter(
      id: id,
      companyId: companyId,
      name: name ?? this.name,
      parentId: parentId ?? this.parentId,
      code: code ?? this.code,
      kind: kind ?? this.kind,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      active: active ?? this.active,
    );
  }
}
