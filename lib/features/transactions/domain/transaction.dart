// Project imports:
import '../../../core/formatting/formatters.dart';

enum TxType {
  expense,
  income;

  static TxType fromString(String? value) =>
      value == 'income' ? TxType.income : TxType.expense;
}

/// Where a transaction came from. Everything the user types is [manual]; the
/// other values are for automatic ingestion (OFX/CSV import, notification
/// reading, and — later — Open Finance via an aggregator). The `wire` value is
/// what's stored in the `source` column (`import` is a Dart keyword, so the enum
/// entry is [imported] but persists as `'import'`). See migration 0021.
enum TxSource {
  manual('manual'),
  imported('import'),
  notification('notification'),
  openFinance('open_finance');

  const TxSource(this.wire);

  final String wire;

  static TxSource fromString(String? value) => switch (value) {
    'import' => TxSource.imported,
    'notification' => TxSource.notification,
    'open_finance' => TxSource.openFinance,
    _ => TxSource.manual,
  };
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
    this.source = TxSource.manual,
    this.externalId,
    this.syncedAt,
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

  /// How this row entered the app. [TxSource.manual] for anything the user
  /// typed; the rest mark automatic ingestion. Requires migration 0021 (falls
  /// back to [TxSource.manual] on older rows / before it's applied).
  final TxSource source;

  /// The provider's transaction id (or a stable hash of an imported receipt/OFX
  /// line) used to dedup re-syncs. Null for [TxSource.manual].
  final String? externalId;

  /// When this row was last pulled/synced from its provider. Null for manual.
  final DateTime? syncedAt;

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
      source: TxSource.fromString(map['source'] as String?),
      externalId: map['external_id'] as String?,
      syncedAt: (map['synced_at'] as String?) == null
          ? null
          : DateTime.parse(map['synced_at'] as String),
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
    TxSource source = TxSource.manual,
    String? externalId,
    DateTime? syncedAt,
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
    // Origem: só enviada quando não é manual, para inserts comuns seguirem
    // funcionando antes da migration 0021 (a coluna tem default 'manual').
    if (source != TxSource.manual) map['source'] = source.wire;
    if (externalId != null) map['external_id'] = externalId;
    if (syncedAt != null) map['synced_at'] = syncedAt.toIso8601String();
    return map;
  }

}
