// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/privacy/privacy_provider.dart';
import 'package:saldocerto/core/session/user_scoped_prefs.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';

// A chave real é escopada por conta (privacy_hide_balance__<uid>).
String _keyFor(String uid) => userScopedKey('privacy_hide_balance', uid)!;

/// Espera o `_load` assíncrono (leitura de SharedPreferences) assentar.
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 30));

ProviderContainer _containerFor(String? uid) {
  final c = ProviderContainer(
    overrides: [authUserIdProvider.overrideWithValue(uid)],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('default visível (false) quando nada está salvo', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor('user-a');
    expect(c.read(privacyProvider), isFalse);
  });

  test('toggle oculta saldos e persiste na chave escopada', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor('user-a');

    await c.read(privacyProvider.notifier).toggle();

    expect(c.read(privacyProvider), isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(_keyFor('user-a')), isTrue);
  });

  test('toggle duas vezes volta a visível', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor('user-a');

    await c.read(privacyProvider.notifier).toggle();
    await c.read(privacyProvider.notifier).toggle();

    expect(c.read(privacyProvider), isFalse);
  });

  test('carrega o valor "oculto" persistido no build', () async {
    SharedPreferences.setMockInitialValues({_keyFor('user-a'): true});
    final c = _containerFor('user-a');

    // build() retorna false síncrono; _load() aplica o valor salvo.
    expect(c.read(privacyProvider), isFalse);
    await _settle();
    expect(c.read(privacyProvider), isTrue);
  });

  test('isolamento: a escolha da conta A não vaza para a conta B', () async {
    // A ocultou o saldo; B nunca mexeu.
    SharedPreferences.setMockInitialValues({_keyFor('user-a'): true});

    final b = _containerFor('user-b');
    expect(b.read(privacyProvider), isFalse);
    await _settle();
    expect(b.read(privacyProvider), isFalse); // B continua visível — não herdou A

    final a = _containerFor('user-a');
    expect(a.read(privacyProvider), isFalse); // dispara build/_load (lazy)
    await _settle();
    expect(a.read(privacyProvider), isTrue); // A mantém a própria escolha
  });

  test('deslogado (uid null) fica visível e não persiste', () async {
    SharedPreferences.setMockInitialValues({});
    final c = _containerFor(null);

    await c.read(privacyProvider.notifier).toggle();
    expect(c.read(privacyProvider), isFalse);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool(_keyFor('user-a')), isNull);
  });
}
