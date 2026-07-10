// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/security/app_lock_provider.dart';

void main() {
  // SharedPreferences usa platform channel; o mock precisa do binding.
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('semeia do appLockInitialProvider (correto já no primeiro frame)', () {
    // Requisito de segurança: o valor precisa estar certo no build(), sem load
    // assíncrono que deixaria o conteúdo brevemente destravado.
    final container = ProviderContainer(overrides: [
      appLockInitialProvider.overrideWithValue(true),
    ]);
    addTearDown(container.dispose);

    expect(container.read(appLockEnabledProvider), isTrue);
  });

  test('default é destravado quando não há override', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    expect(container.read(appLockEnabledProvider), isFalse);
  });

  test('setEnabled atualiza o estado e persiste em SharedPreferences', () async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await container.read(appLockEnabledProvider.notifier).setEnabled(true);

    expect(container.read(appLockEnabledProvider), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(appLockPrefKey), isTrue);
  });
}
