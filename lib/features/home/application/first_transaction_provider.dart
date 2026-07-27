// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/session/account_scoped_flag.dart';

/// Tracks whether the one-time "make your first transaction" nudge — shown right
/// after the first-run tutorial ends — has already been offered.
///
/// `null` while loading, `false` when the nudge should still be offered (new
/// user), `true` once shown. Per-account (see [AccountScopedFlag]).
final firstTransactionPromptProvider = NotifierProvider<FirstTransactionPromptController, bool?>(
  FirstTransactionPromptController.new,
);

class FirstTransactionPromptController extends AccountScopedFlag {
  @override
  String get baseKey => 'first_transaction_prompt_seen';
}
