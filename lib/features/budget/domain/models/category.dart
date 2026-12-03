/// Which 50/30/20 bucket a category belongs to (null = unclassified). Stored as
/// a snake/lower-case string in the `bucket` column. Mirrors the AccountType
/// enum-as-string pattern, but nullable (a category may have no bucket).
enum CategoryBucket {
  needs,
  wants,
  savings;

  static CategoryBucket? fromWire(String? value) {
    switch (value) {
      case 'needs':
        return CategoryBucket.needs;
      case 'wants':
        return CategoryBucket.wants;
      case 'savings':
        return CategoryBucket.savings;
      default:
        return null;
    }
  }

  String get wire => name; // needs / wants / savings
}

/// A user-defined budget category with a monthly spending limit.
class Category {
  const Category({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconKey,
    required this.monthlyLimit,
    this.rolloverEnabled = false,
    this.bucket,
    this.createdAt,
  });

  final String id;
  final String name;
  final int colorValue; // ARGB int
  final String iconKey; // key into CategoryIcons
  final double monthlyLimit;

  /// When true, last month's leftover (limit − spent) carries into this
  /// month's available budget for this category. Opt-in, off by default.
  final bool rolloverEnabled;

  /// The 50/30/20 bucket, or null when unclassified / method not in use.
  final CategoryBucket? bucket;

  /// When the row was created on the server (null while it only exists in the
  /// offline queue). Rollover uses it so a new category doesn't "carry over" a
  /// full limit from a month it didn't exist in.
  final DateTime? createdAt;

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: (map['color'] as num?)?.toInt() ?? 0xFF1E8E5A,
      iconKey: (map['icon'] as String?) ?? 'category',
      monthlyLimit: (map['monthly_limit'] as num?)?.toDouble() ?? 0,
      rolloverEnabled: (map['rollover_enabled'] as bool?) ?? false,
      bucket: CategoryBucket.fromWire(map['bucket'] as String?),
      createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '')?.toLocal(),
    );
  }

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        'name': name,
        'color': colorValue,
        'icon': iconKey,
        'monthly_limit': monthlyLimit,
        'rollover_enabled': rolloverEnabled,
        'bucket': bucket?.wire,
      };

  Map<String, dynamic> toUpdate() => {
        'name': name,
        'color': colorValue,
        'icon': iconKey,
        'monthly_limit': monthlyLimit,
        'rollover_enabled': rolloverEnabled,
        'bucket': bucket?.wire,
      };

  Category copyWith({
    String? name,
    int? colorValue,
    String? iconKey,
    double? monthlyLimit,
    bool? rolloverEnabled,
    CategoryBucket? bucket,
  }) {
    return Category(
      id: id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconKey: iconKey ?? this.iconKey,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      rolloverEnabled: rolloverEnabled ?? this.rolloverEnabled,
      bucket: bucket ?? this.bucket,
      createdAt: createdAt,
    );
  }
}
