/// A fixed monthly bill (rent, subscription, etc.) due on a given day.
class RecurringBill {
  const RecurringBill({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.dueDay,
    required this.active,
  });

  final String id;
  final String? categoryId;
  final String name;
  final double amount;
  final int dueDay; // 1..31
  final bool active;

  factory RecurringBill.fromMap(Map<String, dynamic> map) {
    return RecurringBill(
      id: map['id'] as String,
      categoryId: map['category_id'] as String?,
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      dueDay: (map['due_day'] as num?)?.toInt() ?? 1,
      active: (map['active'] as bool?) ?? true,
    );
  }

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        'category_id': categoryId,
        'name': name,
        'amount': amount,
        'due_day': dueDay,
        'active': active,
      };

  Map<String, dynamic> toUpdate() => {
        'category_id': categoryId,
        'name': name,
        'amount': amount,
        'due_day': dueDay,
        'active': active,
      };

  RecurringBill copyWith({
    String? categoryId,
    String? name,
    double? amount,
    int? dueDay,
    bool? active,
  }) {
    return RecurringBill(
      id: id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDay: dueDay ?? this.dueDay,
      active: active ?? this.active,
    );
  }
}
