/// A spending/category bucket scoped to a company (mirrors `company_categories`).
class CompanyCategory {
  const CompanyCategory({
    required this.id,
    required this.companyId,
    required this.name,
    this.color = 0xFF1E8E5A,
    this.icon = 'wallet',
    this.monthlyLimit,
  });

  final String id;
  final String companyId;
  final String name;
  final int color;
  final String icon;
  final double? monthlyLimit;

  factory CompanyCategory.fromMap(Map<String, dynamic> map) {
    return CompanyCategory(
      id: map['id'] as String,
      companyId: map['company_id'] as String,
      name: (map['name'] as String?) ?? '',
      color: (map['color'] as num?)?.toInt() ?? 0xFF1E8E5A,
      icon: (map['icon'] as String?) ?? 'wallet',
      monthlyLimit: (map['monthly_limit'] as num?)?.toDouble(),
    );
  }

  static Map<String, dynamic> insertMap({
    required String companyId,
    required String name,
    int color = 0xFF1E8E5A,
    String icon = 'wallet',
    double? monthlyLimit,
  }) {
    return {
      'company_id': companyId,
      'name': name,
      'color': color,
      'icon': icon,
      'monthly_limit': ?monthlyLimit,
    };
  }
}
