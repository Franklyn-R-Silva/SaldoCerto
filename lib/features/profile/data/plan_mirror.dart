// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/config/env.dart';
import 'package:saldocerto/core/purchases/premium_controller.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';

/// Mirrors the purchased plan into `profiles.plan` (server-side) whenever it
/// changes to a paid tier. Play Billing stays the source of truth for
/// *granting*; this only makes the entitlement known to the server (future
/// server-gated features, analytics, a web/iOS client).
///
/// Never writes `free` — a device that hasn't restored purchases yet would
/// otherwise clobber a paid plan back to free — and skips writes when the
/// profile already has that plan (no per-launch churn). Watch it from an
/// always-alive signed-in widget (`MainShell`).
final planMirrorProvider = Provider<void>((ref) {
  ref.listen<PlanTier>(planProvider, (_, next) {
    // When server verification is on, the edge function is the trusted writer
    // of profiles.plan — the client must not write it (it would be spoofable).
    if (Env.verifyPurchases) return;
    if (next == PlanTier.free) return;
    final wire = next == PlanTier.pro ? 'pro' : 'no_ads';
    if (ref.read(profileProvider).asData?.value.plan == wire) return;
    ref.read(profileRepositoryProvider).setPlan(wire).ignore();
  }, fireImmediately: true);
});
