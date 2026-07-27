// Project imports:
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

/// A transaction the assistant proposes from natural language ("gastei 20 no
/// mercado"), shown as a confirmation card. It is NOT persisted and NOT written
/// by the server — the actual insert happens client-side, under the user's RLS,
/// only after they tap Confirm. Fields may be null while still being filled in
/// (slot-filling); [ready] on the reply says whether it's complete.
class TxDraft {
  const TxDraft({
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
    this.categoryId,
    this.accountId,
  });

  /// `'expense'` or `'income'`.
  final String type;

  /// Null while the amount is still missing.
  final double? amount;
  final String description;
  final DateTime? date;
  final String? categoryId;
  final String? accountId;

  TxType get txType => type == 'income' ? TxType.income : TxType.expense;

  bool get isComplete =>
      amount != null &&
      amount! > 0 &&
      description.isNotEmpty &&
      date != null &&
      (txType == TxType.income || categoryId != null);

  static String _iso(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  factory TxDraft.fromMap(Map<String, dynamic> m) {
    final raw = m['amount'];
    final amount = raw is num ? raw.toDouble() : double.tryParse('${raw ?? ''}');
    final ds = (m['date'] as String?)?.trim();
    return TxDraft(
      type: (m['type'] as String?) == 'income' ? 'income' : 'expense',
      amount: (amount != null && amount > 0) ? amount : null,
      description: (m['description'] as String?)?.trim() ?? '',
      date: (ds != null && ds.isNotEmpty) ? DateTime.tryParse(ds) : null,
      categoryId: (m['categoryId'] as String?),
      accountId: (m['accountId'] as String?),
    );
  }

  /// The partial draft sent back to the server so the next answer merges into it.
  Map<String, dynamic> toMap() => {
    'type': type,
    if (amount != null) 'amount': amount,
    if (description.isNotEmpty) 'description': description,
    if (date != null) 'date': _iso(date!),
    if (categoryId != null) 'categoryId': categoryId,
    if (accountId != null) 'accountId': accountId,
  };
}
