// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/goals/application/goals_controller.dart';
import 'package:saldocerto/features/goals/domain/models/savings_goal.dart';
import 'package:saldocerto/features/reports/application/reports_providers.dart';

/// Id of the savings goal the user designated as their emergency reserve, or
/// null. Stored locally (SharedPreferences) — no schema change needed — and
/// scoped to the signed-in account so it never points at another account's goal
/// on a shared device (see CLAUDE.md § "Account isolation").
class EmergencyGoalId extends Notifier<String?> {
  static const _base = 'emergency_goal_id';

  /// The SharedPreferences key for the current account, or null when signed out.
  String? _key;

  @override
  String? build() {
    // Re-key (and reload) on account change so the reserve resets to the new
    // account's own choice instead of inheriting the previous one's.
    _key = userScopedKey(_base, ref.watch(authUserIdProvider));
    if (_key == null) return null;
    _load();
    return null;
  }

  Future<void> _load() async {
    final key = _key;
    if (key == null) return;
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(key);
    // Ignore a late load that resolved after the account changed.
    if (_key != key) return;
    if (value != state) state = value;
  }

  Future<void> set(String? id) async {
    final key = _key;
    if (key == null) return;
    state = id;
    final prefs = await SharedPreferences.getInstance();
    if (id == null) {
      await prefs.remove(key);
    } else {
      await prefs.setString(key, id);
    }
  }
}

final emergencyGoalIdProvider = NotifierProvider<EmergencyGoalId, String?>(EmergencyGoalId.new);

/// Average monthly burn over the last 6 months, used to size the emergency
/// reserve (× 6). The burn is the full cost of living — variable spend + fixed
/// bills ([MonthTotal.spent]) — but the average is taken only over months that
/// had real logged activity ([MonthTotal.variableSpent] > 0). Fixed bills recur
/// every month, so without this filter months before the user started using the
/// app (bills but no transactions) would be counted as low-spend months and
/// deflate the average, making the recommended reserve too small. Returns 0
/// until there is at least one active month.
final avgMonthlyExpensesProvider = Provider<double>((ref) {
  final totals = ref.watch(monthlyTotalsProvider).asData?.value ?? const [];
  final active = totals.where((t) => t.variableSpent > 0).toList();
  if (active.isEmpty) return 0;
  return active.fold<double>(0, (s, t) => s + t.spent) / active.length;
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
  double get progress => recommended <= 0 ? 0 : (saved / recommended).clamp(0.0, 1.0).toDouble();
}

/// The status for the designated reserve goal, or null when none is set or the
/// goal no longer exists.
final emergencyStatusProvider = Provider<EmergencyStatus?>((ref) {
  final id = ref.watch(emergencyGoalIdProvider);
  if (id == null) return null;
  final goals = ref.watch(goalsControllerProvider).asData?.value ?? const <SavingsGoal>[];
  SavingsGoal? goal;
  for (final g in goals) {
    if (g.id == id) goal = g;
  }
  if (goal == null) return null;
  return EmergencyStatus(saved: goal.savedAmount, avgMonthly: ref.watch(avgMonthlyExpensesProvider));
});
