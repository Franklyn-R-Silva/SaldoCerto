// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import '../../reports/presentation/reports_providers.dart';
import '../domain/savings_goal.dart';
import 'goals_controller.dart';

/// Id of the savings goal the user designated as their emergency reserve, or
/// null. Stored locally (SharedPreferences) — no schema change needed.
class EmergencyGoalId extends Notifier<String?> {
  static const _key = 'emergency_goal_id';

  @override
  String? build() {
    _load();
    return null;
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_key);
    if (value != state) state = value;
  }

  Future<void> set(String? id) async {
    state = id;
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(_key);
    } else {
      await prefs.setString(_key, id);
    }
  }
}

final emergencyGoalIdProvider =
    NotifierProvider<EmergencyGoalId, String?>(EmergencyGoalId.new);

/// Average monthly expense over the last 6 months (only months with any spend,
/// so brand-new users aren't diluted by empty months). Reuses the reports
/// [monthlyTotalsProvider]. Returns 0 until there is data.
final avgMonthlyExpensesProvider = Provider<double>((ref) {
  final totals = ref.watch(monthlyTotalsProvider).asData?.value ?? const [];
  final withSpend = totals.where((t) => t.spent > 0).toList();
  if (withSpend.isEmpty) return 0;
  return withSpend.fold<double>(0, (s, t) => s + t.spent) / withSpend.length;
});

/// The emergency reserve status: how many months of expenses are saved and the
/// recommended target (6 months). Pure so it can be unit-tested.
class EmergencyStatus {
  const EmergencyStatus({required this.saved, required this.avgMonthly});
  final double saved;
  final double avgMonthly;

  double get monthsSaved => avgMonthly <= 0 ? 0 : saved / avgMonthly;

  /// Classic 6-months-of-expenses cushion.
  double get recommended => avgMonthly * 6;

  /// Progress toward the 6-month cushion, clamped to [0, 1].
  double get progress =>
      recommended <= 0 ? 0 : (saved / recommended).clamp(0.0, 1.0).toDouble();
}

/// The status for the designated reserve goal, or null when none is set or the
/// goal no longer exists.
final emergencyStatusProvider = Provider<EmergencyStatus?>((ref) {
  final id = ref.watch(emergencyGoalIdProvider);
  if (id == null) return null;
  final goals =
      ref.watch(goalsControllerProvider).asData?.value ?? const <SavingsGoal>[];
  SavingsGoal? goal;
  for (final g in goals) {
    if (g.id == id) goal = g;
  }
  if (goal == null) return null;
  return EmergencyStatus(
    saved: goal.savedAmount,
    avgMonthly: ref.watch(avgMonthlyExpensesProvider),
  );
});
