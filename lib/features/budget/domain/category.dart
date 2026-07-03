/// A user-defined budget category with a monthly spending limit.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconKey,
    required this.monthlyLimit,
    this.rolloverEnabled = false,
  });

  final String id;
  final String name;
  final int colorValue; // ARGB int
  final String iconKey; // key into CategoryIcons
  final double monthlyLimit;

  /// When true, last month's leftover (limit − spent) carries into this
  /// month's available budget for this category. Opt-in, off by default.
  final bool rolloverEnabled;

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: (map['color'] as num?)?.toInt() ?? 0xFF1E8E5A,
      iconKey: (map['icon'] as String?) ?? 'category',
      monthlyLimit: (map['monthly_limit'] as num?)?.toDouble() ?? 0,
      rolloverEnabled: (map['rollover_enabled'] as bool?) ?? false,
    );
  }

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        'name': name,
        'color': colorValue,
        'icon': iconKey,
        'monthly_limit': monthlyLimit,
        'rollover_enabled': rolloverEnabled,
      };

  Map<String, dynamic> toUpdate() => {
        'name': name,
        'color': colorValue,
        'icon': iconKey,
        'monthly_limit': monthlyLimit,
        'rollover_enabled': rolloverEnabled,
      };

  Category copyWith({
    String? name,
    int? colorValue,
    String? iconKey,
    double? monthlyLimit,
    bool? rolloverEnabled,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      rolloverEnabled: rolloverEnabled ?? this.rolloverEnabled,
    );
  }
}
