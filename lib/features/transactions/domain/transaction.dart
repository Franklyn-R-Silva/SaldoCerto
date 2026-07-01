enum TxType {
  expense,
  income;

  static TxType fromString(String? value) =>
      value == 'income' ? TxType.income : TxType.expense;
}

/// A single money movement (expense or income) on a date.
class Tx {
  const Tx({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.description,
    required this.occurredOn,
    required this.type,
  });

  final String id;
  final String? categoryId;
  final double amount;
  final String description;
  final DateTime occurredOn;
  final TxType type;

  factory Tx.fromMap(Map<String, dynamic> map) {
    return Tx(
      id: map['id'] as String,
      categoryId: map['category_id'] as String?,
      amount: (map['amount'] as num).toDouble(),
      description: (map['description'] as String?) ?? '',
      occurredOn: DateTime.parse(map['occurred_on'] as String),
      type: TxType.fromString(map['type'] as String?),
    );
  }

  static Map<String, dynamic> insertMap({
    required String userId,
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    required TxType type,
  }) {
    return {
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'occurred_on': _dateOnly(occurredOn),
      'type': type.name,
    };
  }

  static String _dateOnly(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-'
      '${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';
}
