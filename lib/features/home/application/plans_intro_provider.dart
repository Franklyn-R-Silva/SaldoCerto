// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/session/account_scoped_flag.dart';

/// Tracks whether the one-time plans page — offered once right after onboarding
/// (after the first-transaction nudge) — has already been shown.
///
/// `null` while loading, `false` when it should still be shown, `true` once
/// seen. Per-account (see [AccountScopedFlag]).
final plansIntroSeenProvider = NotifierProvider<PlansIntroController, bool?>(PlansIntroController.new);

class PlansIntroController extends AccountScopedFlag {
  @override
  String get baseKey => 'plans_intro_seen';
}
