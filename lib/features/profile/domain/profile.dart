/// The user's financial profile (one row per auth user).
class Profile {
  const Profile({
    required this.id,
    this.fullName,
    required this.monthlySalary,
    this.currency = 'BRL',
  });

  final String id;
  final String? fullName;
  final double monthlySalary;
  final String currency;

  /// Onboarding is complete once a salary has been set.
  bool get hasSalary => monthlySalary > 0;

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      fullName: map['full_name'] as String?,
      monthlySalary: (map['monthly_salary'] as num?)?.toDouble() ?? 0,
      currency: (map['currency'] as String?) ?? 'BRL',
    );
  }

  Profile copyWith({String? fullName, double? monthlySalary}) {
    return Profile(
      id: id,
      fullName: fullName ?? this.fullName,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      currency: currency,
    );
  }
}
