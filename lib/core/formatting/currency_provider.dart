// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/formatting/currency.dart';
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/profile/data/profile_repository.dart';

/// The user's active display currency.
///
/// Syncs from `profiles.currency` on load and keeps the static [Formatters]
/// currency in sync so every `Formatters.money` call uses the chosen symbol.
/// The app watches this provider at the root (`app/app.dart`) so changing the
/// currency reformats the whole tree.
final currencyProvider = NotifierProvider<CurrencyController, AppCurrency>(CurrencyController.new);

class CurrencyController extends Notifier<AppCurrency> {
  @override
  AppCurrency build() {
    final code = ref.watch(profileProvider).asData?.value.currency;
    final currency = AppCurrency.fromCode(code);
    Formatters.currency = currency;
    return currency;
  }

  /// Changes the display currency: updates the formatter, the state and persists
  /// it. We do NOT invalidate the profile here to avoid a transient reset to the
  /// default while it refetches — the state already reflects the new choice.
  Future<void> setCurrency(AppCurrency currency) async {
    Formatters.currency = currency;
    state = currency;
    await ref.read(profileRepositoryProvider).updateCurrency(currency.code);
  }
}
