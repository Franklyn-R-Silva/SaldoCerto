// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/purchases/premium_controller.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';

/// Master switch for the freemium paywall. Flip to `false` to unlock every
/// premium feature for everyone (a one-line, reversible kill switch — e.g. to
/// pull the paywall while validating).
const bool kFreemiumEnabled = true;

/// Free-tier limits — the split from the Council's Round 1 paywall.
const int kFreeCategoryLimit = 8;
const int kFreeGoalLimit = 1;
const int kFreeHistoryMonths = 3;

/// Whether the user has premium access, **regardless of how it was granted**:
/// a Pix/Stripe payment recorded as `profiles.plan = 'pro'` (the Council's
/// chosen channel), or a legacy Play Billing entitlement still honored. This is
/// the single provider every feature gate reads.
final premiumUnlockedProvider = Provider<bool>((ref) {
  if (!kFreemiumEnabled) return true;
  final plan = ref.watch(profileProvider).asData?.value.plan;
  if (plan == 'pro') return true;
  // Honor a legacy store purchase (and the debug FORCE_PLAN override).
  return ref.watch(isProProvider);
});

/// Whether a free user may still add a category (premium = unlimited).
bool canAddCategory({required bool premium, required int currentCount}) => premium || currentCount < kFreeCategoryLimit;

/// Whether a free user may still add a goal/reserve (premium = unlimited).
bool canAddGoal({required bool premium, required int currentCount}) => premium || currentCount < kFreeGoalLimit;

/// Whether history/reports beyond the free window are available.
bool canViewFullHistory({required bool premium}) => premium;
