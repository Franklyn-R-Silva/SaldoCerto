// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/purchases/premium_controller.dart';

/// Fake that skips the store [_init] so tests don't touch the platform channel.
class _FakePremium extends PremiumController {
  _FakePremium(this._seed);
  final PremiumState _seed;
  @override
  PremiumState build() => _seed;
}

ProviderContainer _containerFor(PremiumState state) {
  final c = ProviderContainer(overrides: [
    premiumControllerProvider.overrideWith(() => _FakePremium(state)),
  ]);
  return c;
}

void main() {
  group('planProvider maps ownership to a PlanTier', () {
    test('nothing owned -> free', () {
      final c = _containerFor(const PremiumState());
      addTearDown(c.dispose);
      expect(c.read(planProvider), PlanTier.free);
    });

    test('ads removed only -> noAds', () {
      final c = _containerFor(const PremiumState(adsRemoved: true));
      addTearDown(c.dispose);
      expect(c.read(planProvider), PlanTier.noAds);
    });

    test('pro (with ads removed) -> pro', () {
      final c =
          _containerFor(const PremiumState(adsRemoved: true, isPro: true));
      addTearDown(c.dispose);
      expect(c.read(planProvider), PlanTier.pro);
    });

    test('pro takes precedence even if adsRemoved is somehow false', () {
      // Pro is checked first, so an inconsistent state still resolves to pro.
      final c = _containerFor(const PremiumState(isPro: true));
      addTearDown(c.dispose);
      expect(c.read(planProvider), PlanTier.pro);
    });
  });
}
