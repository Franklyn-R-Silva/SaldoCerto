// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Project imports:
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/transactions/domain/transaction.dart';
import 'package:saldocerto/features/transactions/domain/tx_template.dart';
import 'package:saldocerto/features/transactions/presentation/transactions_controller.dart';
import 'package:saldocerto/features/transactions/presentation/tx_templates_provider.dart';

/// A controllable stand-in for the signed-in user id, to simulate logging out of
/// one account and into another on the same device.
class _UserId extends Notifier<String?> {
  @override
  String? build() => 'user-a';
  void set(String? value) => state = value;
}

final _userIdProvider = NotifierProvider<_UserId, String?>(_UserId.new);

/// Lets the provider's async `_load` (SharedPreferences read) settle.
Future<void> _settle() => Future<void>.delayed(const Duration(milliseconds: 30));

TxTemplate _template(String id) => TxTemplate(
      id: id,
      label: 'Fav $id',
      type: TxType.expense,
      amount: 10,
      description: 'x',
    );

/// Regression tests for the "data from one account bled into another after
/// logout + login on the same device" bug. Device-local SharedPreferences state
/// used a fixed key, so every account shared one store. State must now be scoped
/// to the signed-in account (see CLAUDE.md § "Account isolation").
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('quick-entry favorites do NOT bleed between accounts', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer(overrides: [
      authUserIdProvider.overrideWith((ref) => ref.watch(_userIdProvider)),
    ]);
    addTearDown(c.dispose);
    c.listen(txTemplatesProvider, (_, _) {});

    // Account A saves a favorite.
    await c.read(txTemplatesProvider.notifier).add(_template('a1'));
    expect(c.read(txTemplatesProvider).map((t) => t.id), ['a1']);

    // Log out of A and into B — B must start with an empty list, not A's.
    c.read(_userIdProvider.notifier).set('user-b');
    await _settle();
    expect(c.read(txTemplatesProvider), isEmpty,
        reason: "account B must not see account A's favorites");

    // B saves its own favorite; then switching back to A restores A's only.
    await c.read(txTemplatesProvider.notifier).add(_template('b1'));
    c.read(_userIdProvider.notifier).set('user-a');
    await _settle();
    expect(c.read(txTemplatesProvider).map((t) => t.id), ['a1']);
  });

  test('selected month resets to the current month on account change', () async {
    SharedPreferences.setMockInitialValues({});
    final c = ProviderContainer(overrides: [
      authUserIdProvider.overrideWith((ref) => ref.watch(_userIdProvider)),
    ]);
    addTearDown(c.dispose);
    c.listen(selectedMonthProvider, (_, _) {});

    final now = DateTime.now();
    final thisMonth = DateTime(now.year, now.month);

    // Account A browses a different month.
    c.read(selectedMonthProvider.notifier).next();
    expect(c.read(selectedMonthProvider), isNot(thisMonth));

    // Switching accounts must land back on the current month, not A's choice.
    c.read(_userIdProvider.notifier).set('user-b');
    expect(c.read(selectedMonthProvider), thisMonth);
  });
}
