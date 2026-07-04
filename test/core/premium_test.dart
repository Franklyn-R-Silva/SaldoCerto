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
          isPremium: false, available: true, price: 'R\$ 5,00', loading: false);
      final after = s.copyWith(isPremium: true);
      expect(after.isPremium, isTrue);
      expect(after.available, isTrue);
      expect(after.price, 'R\$ 5,00');
      expect(after.loading, isFalse);
    });

    test('clears error when not provided', () {
      const s = PremiumState(error: 'boom');
      expect(s.copyWith(loading: false).error, isNull);
    });
  });

  group('isPremiumProvider gate', () {
    test('true when the controller reports premium', () {
      final c = ProviderContainer(overrides: [
        premiumControllerProvider
            .overrideWith(() => _FakePremium(const PremiumState(isPremium: true))),
      ]);
      addTearDown(c.dispose);
      expect(c.read(isPremiumProvider), isTrue);
    });

    test('false by default (ads shown)', () {
      final c = ProviderContainer(overrides: [
        premiumControllerProvider.overrideWith(
            () => _FakePremium(const PremiumState(isPremium: false))),
      ]);
      addTearDown(c.dispose);
      expect(c.read(isPremiumProvider), isFalse);
    });
  });
}
