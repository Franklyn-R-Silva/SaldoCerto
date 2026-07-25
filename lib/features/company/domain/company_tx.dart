// Project imports:
import '../../../core/formatting/formatters.dart';
import '../../transactions/domain/transaction.dart' show TxType;

/// Settlement status of a company entry: already settled (cash moved) or a
/// pending payable/receivable (a due bill or an invoice not yet paid).
enum CompanyTxStatus {
  settled,
  pending;

  static CompanyTxStatus fromName(String? raw) =>
      raw == 'pending' ? CompanyTxStatus.pending : CompanyTxStatus.settled;
}

/// A company ledger entry (expense or income), optionally with a due date for
/// accounts payable/receivable. Mirrors `company_transactions`.
class CompanyTx {
  const CompanyTx({
    required this.id,
    required this.companyId,
    this.createdBy,
    this.categoryId,
    required this.amount,
    this.description = '',
    required this.occurredOn,
    this.type = TxType.expense,
    this.dueDate,
    this.status = CompanyTxStatus.settled,
  });

  final String id;
  final String companyId;
  final String? createdBy;
  final String? categoryId;
  final double amount;
  final String description;
  final DateTime occurredOn;
  final TxType type;
  final DateTime? dueDate;
  final CompanyTxStatus status;

  bool get isExpense => type == TxType.expense;
  bool get isIncome => type == TxType.income;
  bool get isPending => status == CompanyTxStatus.pending;

  factory CompanyTx.fromMap(Map<String, dynamic> map) {
    return CompanyTx(
      id: map['id'] as String,
      companyId: map['company_id'] as String,
      createdBy: map['created_by'] as String?,
      categoryId: map['category_id'] as String?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      description: (map['description'] as String?) ?? '',
      occurredOn: DateTime.parse(map['occurred_on'] as String),
      type: (map['type'] as String?) == 'income' ? TxType.income : TxType.expense,
      dueDate: (map['due_date'] as String?) != null
          ? DateTime.parse(map['due_date'] as String)
          : null,
      status: CompanyTxStatus.fromName(map['status'] as String?),
    );
  }

  /// Row for insert. `created_by` is set to the signed-in user by the caller.
  static Map<String, dynamic> insertMap({
    required String companyId,
    required String createdBy,
    String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    TxType type = TxType.expense,
    DateTime? dueDate,
    CompanyTxStatus status = CompanyTxStatus.settled,
  }) {
    return {
      'company_id': companyId,
      'created_by': createdBy,
      'category_id': ?categoryId,
      'amount': amount,
      'description': description,
      'occurred_on': Formatters.isoDate(occurredOn),
      'type': type.name,
      if (dueDate != null) 'due_date': Formatters.isoDate(dueDate),
      'status': status.name,
    };
  }
}
