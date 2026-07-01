/// A savings goal: put aside money toward a target (e.g. an emergency fund).
class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
  });

  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;

  double get progress => targetAmount <= 0
      ? 0
      : (savedAmount / targetAmount).clamp(0.0, 1.0).toDouble();
  double get remaining =>
      (targetAmount - savedAmount).clamp(0.0, double.infinity).toDouble();
  bool get achieved => targetAmount > 0 && savedAmount >= targetAmount;

  factory SavingsGoal.fromMap(Map<String, dynamic> map) {
    return SavingsGoal(
      id: map['id'] as String,
      name: map['name'] as String,
      targetAmount: (map['target_amount'] as num).toDouble(),
      savedAmount: (map['saved_amount'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        'name': name,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
      };

  Map<String, dynamic> toUpdate() => {
        'name': name,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
      };

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? savedAmount,
  }) {
    return SavingsGoal(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
    );
  }
}
