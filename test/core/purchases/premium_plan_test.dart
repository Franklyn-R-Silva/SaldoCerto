// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/purchases/premium_controller.dart';

/// A [PremiumController] with a fixed state, so the derived entitlement
/// providers can be tested without the Play Billing platform channel (overriding
/// [build] skips `_init`).
class _FixedPremium extends PremiumController {
  _FixedPremium(this._state);
  final PremiumState _state;

  @override
  PremiumState build() => _state;
}

ProviderContainer _containerFor(PremiumState state) {
  final c = ProviderContainer(overrides: [
    premiumControllerProvider.overrideWith(() => _FixedPremium(state)),
  ]);
  addTearDown(c.dispose);
  return c;
}

/// Verifies the plan-tier derivation: what the user owns → [PlanTier] and the
/// `isPremium` / `isPro` gates. Ownership itself comes from Play Billing (source
/// of truth) and the server-side `verify-purchase` antifraud (edge function),
/// which are not exercised here.
void main() {
  test('owning Pro → pro tier, ads removed and Pro unlocked', () {
    final c = _containerFor(
        const PremiumState(loading: false, isPro: true, adsRemoved: true));
    expect(c.read(planProvider), PlanTier.pro);
    expect(c.read(isPremiumProvider), isTrue);
    expect(c.read(isProProvider), isTrue);
  });

  test('owning remove-ads only → noAds tier, not Pro', () {
    final c =
        _containerFor(const PremiumState(loading: false, adsRemoved: true));
    expect(c.read(planProvider), PlanTier.noAds);
    expect(c.read(isPremiumProvider), isTrue);
    expect(c.read(isProProvider), isFalse);
  });

  test('owning nothing → free tier, ads shown', () {
    final c = _containerFor(const PremiumState(loading: false));
    expect(c.read(planProvider), PlanTier.free);
    expect(c.read(isPremiumProvider), isFalse);
    expect(c.read(isProProvider), isFalse);
  });

  test('Pro takes precedence over remove-ads when both are flagged', () {
    final c = _containerFor(
        const PremiumState(loading: false, isPro: true, adsRemoved: true));
    expect(c.read(planProvider), PlanTier.pro);
  });
}
