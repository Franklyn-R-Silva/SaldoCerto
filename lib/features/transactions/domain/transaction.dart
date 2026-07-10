// Project imports:
import '../../../core/formatting/formatters.dart';

enum TxType {
  expense,
  income;

  static TxType fromString(String? value) =>
      value == 'income' ? TxType.income : TxType.expense;
}

/// A single money movement (expense or income) on a date.
///
/// Installment purchases are stored as N rows sharing [installmentGroup], each
/// with its own [installmentNumber] of [installmentTotal] and month.
class Tx {
  const Tx({
    required this.id,
    required this.categoryId,
    required this.amount,
    required this.description,
    required this.occurredOn,
    required this.type,
    DateTime? competenceDate,
    this.accountId,
    this.installmentGroup,
    this.installmentNumber,
    this.installmentTotal,
    this.transferGroup,
    this.tags = const [],
  }) : competenceDate = competenceDate ?? occurredOn;

  final String id;
  final String? categoryId;
  final double amount;
  final String description;
  final DateTime occurredOn;
  final TxType type;

  /// The month this transaction counts toward for the balance and monthly
  /// budget. Equals [occurredOn] for most rows; for a credit-card purchase it is
  /// the month the card's invoice closes (see `competenceFor`), so a purchase
  /// made after the card closed lands on the next invoice's month. Falls back to
  /// [occurredOn] for rows created before the `competence_date` column existed.
  final DateTime competenceDate;
  final String? accountId;
  final String? installmentGroup;
  final int? installmentNumber;
  final int? installmentTotal;

  /// Free-form labels (e.g. "viagem", "reembolsável") for cross-category
  /// grouping and filtering. Stored as a Postgres `text[]`; never null.
  final List<String> tags;

  /// Set on both legs (source expense + destination income) of a transfer /
  /// bill payment, so they can be deleted as a pair.
  final String? transferGroup;

  /// True when this row is one parcel of a multi-installment purchase.
  bool get isInstallment => (installmentTotal ?? 1) > 1;

  /// True when this row is one leg of a transfer / bill payment.
  bool get isTransfer => transferGroup != null;

  /// e.g. "3/12" for the third of twelve parcels.
  String? get installmentLabel =>
      isInstallment ? '$installmentNumber/$installmentTotal' : null;

  factory Tx.fromMap(Map<String, dynamic> map) {
    return Tx(
      id: map['id'] as String,
      categoryId: map['category_id'] as String?,
      amount: (map['amount'] as num).toDouble(),
      description: (map['description'] as String?) ?? '',
      occurredOn: DateTime.parse(map['occurred_on'] as String),
      type: TxType.fromString(map['type'] as String?),
      competenceDate: (map['competence_date'] as String?) == null
          ? null
          : DateTime.parse(map['competence_date'] as String),
      accountId: map['account_id'] as String?,
      installmentGroup: map['installment_group'] as String?,
      installmentNumber: (map['installment_number'] as num?)?.toInt(),
      installmentTotal: (map['installment_total'] as num?)?.toInt(),
      transferGroup: map['transfer_group'] as String?,
      tags: (map['tags'] as List?)?.cast<String>() ?? const [],
    );
  }

  static Map<String, dynamic> insertMap({
    required String userId,
    required String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    required TxType type,
    DateTime? competenceDate,
    String? accountId,
    String? installmentGroup,
    int? installmentNumber,
    int? installmentTotal,
    String? transferGroup,
    List<String> tags = const [],
  }) {
    final map = <String, dynamic>{
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'description': description,
      'occurred_on': Formatters.isoDate(occurredOn),
      // Defaults to the purchase date; the caller passes the card's invoice month
      // for credit-card purchases (see competenceFor). Requires migration 0016.
      'competence_date': Formatters.isoDate(competenceDate ?? occurredOn),
      'type': type.name,
    };
    // Send the optional columns only when used, so plain expenses keep working
    // even before migrations 0002/0004/0006/0009 are applied.
    if (accountId != null) map['account_id'] = accountId;
    if (installmentTotal != null) {
      map['installment_group'] = installmentGroup;
      map['installment_number'] = installmentNumber;
      map['installment_total'] = installmentTotal;
    }
    if (transferGroup != null) map['transfer_group'] = transferGroup;
    if (tags.isNotEmpty) map['tags'] = tags;
    return map;
  }

}
