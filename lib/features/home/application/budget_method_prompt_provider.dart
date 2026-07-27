// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/session/account_scoped_flag.dart';

/// Tracks whether the one-time "try the 50/30/20 method?" invite — offered once
/// to existing users after onboarding — has already been shown.
///
/// `null` while loading, `false` when it should still be shown, `true` once
/// seen. Per-account (see [AccountScopedFlag]).
final budgetMethodPromptSeenProvider = NotifierProvider<BudgetMethodPromptController, bool?>(
  BudgetMethodPromptController.new,
);

class BudgetMethodPromptController extends AccountScopedFlag {
  @override
  String get baseKey => 'budget_method_prompt_seen';
}
