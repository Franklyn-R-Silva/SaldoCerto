// Project imports:
import '../../../core/formatting/formatters.dart';

/// A savings goal: put aside money toward a target (e.g. an emergency fund).
class SavingsGoal {
  const SavingsGoal({
    required this.id,
    required this.name,
    required this.targetAmount,
    required this.savedAmount,
    this.targetDate,
  });

  final String id;
  final String name;
  final double targetAmount;
  final double savedAmount;

  /// Optional deadline. When set, the app suggests a monthly deposit to reach
  /// the target by this date. Null = no deadline.
  final DateTime? targetDate;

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
      targetDate: DateTime.tryParse((map['target_date'] as String?) ?? ''),
    );
  }

  Map<String, dynamic> toInsert(String userId) => {
        'user_id': userId,
        'name': name,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
        'target_date': targetDate == null ? null : Formatters.isoDate(targetDate!),
      };

  Map<String, dynamic> toUpdate() => {
        'name': name,
        'target_amount': targetAmount,
        'saved_amount': savedAmount,
        'target_date': targetDate == null ? null : Formatters.isoDate(targetDate!),
      };

  /// Sentinel so [copyWith] can tell "keep the current date" apart from an
  /// explicit "clear it to null".
  static const _keepDate = Object();

  SavingsGoal copyWith({
    String? name,
    double? targetAmount,
    double? savedAmount,
    Object? targetDate = _keepDate,
  }) {
    return SavingsGoal(
      id: id,
      name: name ?? this.name,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      targetDate: identical(targetDate, _keepDate)
          ? this.targetDate
          : targetDate as DateTime?,
    );
  }
}
