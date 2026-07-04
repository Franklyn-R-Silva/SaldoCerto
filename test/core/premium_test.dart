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

void main() {
  group('PremiumState.copyWith', () {
    test('updates the given field and preserves the rest', () {
      const s = PremiumState(
          adsRemoved: false,
          available: true,
          removeAdsPrice: 'R\$ 4,99',
          loading: false);
      final after = s.copyWith(adsRemoved: true);
      expect(after.adsRemoved, isTrue);
      expect(after.available, isTrue);
      expect(after.removeAdsPrice, 'R\$ 4,99');
      expect(after.loading, isFalse);
    });

    test('clears error when not provided', () {
      const s = PremiumState(error: 'boom');
      expect(s.copyWith(loading: false).error, isNull);
    });
  });

  group('premium gates', () {
    test('remove-ads owner: ads hidden but not Pro', () {
      final c = ProviderContainer(overrides: [
        premiumControllerProvider.overrideWith(
            () => _FakePremium(const PremiumState(adsRemoved: true))),
      ]);
      addTearDown(c.dispose);
      expect(c.read(isPremiumProvider), isTrue);
      expect(c.read(isProProvider), isFalse);
    });

    test('Pro owner: both ads hidden and Pro unlocked', () {
      final c = ProviderContainer(overrides: [
        premiumControllerProvider.overrideWith(() =>
            _FakePremium(const PremiumState(adsRemoved: true, isPro: true))),
      ]);
      addTearDown(c.dispose);
      expect(c.read(isPremiumProvider), isTrue);
      expect(c.read(isProProvider), isTrue);
    });

    test('default: ads shown, not Pro', () {
      final c = ProviderContainer(overrides: [
        premiumControllerProvider
            .overrideWith(() => _FakePremium(const PremiumState())),
      ]);
      addTearDown(c.dispose);
      expect(c.read(isPremiumProvider), isFalse);
      expect(c.read(isProProvider), isFalse);
    });
  });
}
