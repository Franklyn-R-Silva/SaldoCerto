/// The user's financial profile (one row per auth user).
class Profile {
  const Profile({
    required this.id,
    this.fullName,
    required this.monthlySalary,
    this.currency = 'BRL',
    this.tutorialsSeen = const <String>[],
    this.tutorialsArmed = false,
    this.plan = 'free',
    this.budgetMethod = 'none',
  });

  final String id;
  final String? fullName;
  final double monthlySalary;
  final String currency;

  /// Active budgeting method: `none` (default) or `m503020` (the 50/30/20 rule).
  final String budgetMethod;

  /// Whether the 50/30/20 budgeting method is turned on.
  bool get uses503020 => budgetMethod == 'm503020';

  /// The user's plan mirrored from Play Billing: `free`, `no_ads` or `pro`.
  /// Play Billing remains the source of truth for granting; this is server-side
  /// knowledge of the entitlement.
  final String plan;

  /// Ids of guided tours already shown to this user (persisted server-side so
  /// "seen once" follows the account across devices).
  final List<String> tutorialsSeen;

  /// Whether auto-tours are enabled for this user (true for brand-new signups;
  /// false for pre-existing users so tutorials never suddenly appear).
  final bool tutorialsArmed;

  /// Onboarding is complete once a salary has been set.
  bool get hasSalary => monthlySalary > 0;

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      fullName: map['full_name'] as String?,
      monthlySalary: (map['monthly_salary'] as num?)?.toDouble() ?? 0,
      currency: (map['currency'] as String?) ?? 'BRL',
      tutorialsSeen: (map['tutorials_seen'] as List?)?.cast<String>() ?? const <String>[],
      tutorialsArmed: (map['tutorials_armed'] as bool?) ?? false,
      plan: (map['plan'] as String?) ?? 'free',
      budgetMethod: (map['budget_method'] as String?) ?? 'none',
    );
  }

  Profile copyWith({String? fullName, double? monthlySalary}) {
    return Profile(
      id: id,
      fullName: fullName ?? this.fullName,
      monthlySalary: monthlySalary ?? this.monthlySalary,
      currency: currency,
      tutorialsSeen: tutorialsSeen,
      tutorialsArmed: tutorialsArmed,
      plan: plan,
      budgetMethod: budgetMethod,
    );
  }
}
