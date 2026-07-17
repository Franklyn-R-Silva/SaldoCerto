// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/widgets/drawer/drawer_providers.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('drawerCollapsedProvider', () {
    test('defaults to expanded (false)', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(drawerCollapsedProvider), isFalse);
    });

    test('set(true) flips the state and persists', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(drawerCollapsedProvider.notifier).set(true);
      expect(c.read(drawerCollapsedProvider), isTrue);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool('drawer_collapsed'), isTrue);
    });

    test('loads a previously saved value', () async {
      SharedPreferences.setMockInitialValues({'drawer_collapsed': true});
      final c = ProviderContainer();
      addTearDown(c.dispose);
      c.read(drawerCollapsedProvider); // trigger build + async _load
      await Future<void>.delayed(const Duration(milliseconds: 10));
      expect(c.read(drawerCollapsedProvider), isTrue);
    });

    test('toggle flips back and forth', () async {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      await c.read(drawerCollapsedProvider.notifier).toggle();
      expect(c.read(drawerCollapsedProvider), isTrue);
      await c.read(drawerCollapsedProvider.notifier).toggle();
      expect(c.read(drawerCollapsedProvider), isFalse);
    });
  });

  group('drawerSelectedProvider', () {
    test('starts null, select sets, clear resets', () {
      final c = ProviderContainer();
      addTearDown(c.dispose);
      expect(c.read(drawerSelectedProvider), isNull);
      c.read(drawerSelectedProvider.notifier).select('reports');
      expect(c.read(drawerSelectedProvider), 'reports');
      c.read(drawerSelectedProvider.notifier).clear();
      expect(c.read(drawerSelectedProvider), isNull);
    });
  });
}
