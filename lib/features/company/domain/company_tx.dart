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

/// How the money moved. Persisted as its [name]; null when unspecified.
enum PaymentMethod {
  dinheiro,
  pix,
  debito,
  credito,
  boleto,
  transferencia,
  cheque;

  static PaymentMethod? fromName(String? raw) => switch (raw) {
        'dinheiro' => PaymentMethod.dinheiro,
        'pix' => PaymentMethod.pix,
        'debito' => PaymentMethod.debito,
        'credito' => PaymentMethod.credito,
        'boleto' => PaymentMethod.boleto,
        'transferencia' => PaymentMethod.transferencia,
        'cheque' => PaymentMethod.cheque,
        _ => null,
      };
}

/// Where an expense stands in the approval flow (migration 0041).
///
/// This is a SEPARATE axis from [CompanyTxStatus]: that one answers "did the
/// money move?", this one answers "was the spend authorised?". An expense can
/// be [approved] and still unpaid. Never conflate the two — the cash-flow,
/// calendar and DRE screens all read `status`, not this.
enum ExpenseApproval {
  /// Outside the flow entirely — every pre-0041 row and every entry in a
  /// `flat` company.
  none,
  draft,
  submitted,
  approved,
  rejected,
  paid;

  static ExpenseApproval fromName(String? raw) => switch (raw) {
        'draft' => ExpenseApproval.draft,
        'submitted' => ExpenseApproval.submitted,
        'approved' => ExpenseApproval.approved,
        'rejected' => ExpenseApproval.rejected,
        'paid' => ExpenseApproval.paid,
        _ => ExpenseApproval.none,
      };

  bool get isInFlow => this != ExpenseApproval.none;
  bool get awaitsDecision => this == ExpenseApproval.submitted;

  /// States the author may still send for approval — mirrors the origin states
  /// accepted by `company_expense_submit`.
  bool get canSubmit =>
      this == ExpenseApproval.none ||
      this == ExpenseApproval.draft ||
      this == ExpenseApproval.rejected;

  /// Once submitted, the author can no longer edit the entry; the `company tx
  /// update` policy enforces the same rule server-side.
  bool get canAuthorEdit => canSubmit;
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
    this.paymentMethod,
    this.isProLabore = false,
    this.costCenterId,
    this.approval = ExpenseApproval.none,
    this.submittedAt,
    this.approvedBy,
    this.approvedAt,
    this.rejectionReason,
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

  /// How the money moved (migration 0036); null when unspecified.
  final PaymentMethod? paymentMethod;

  /// Whether this expense is a pró-labore withdrawal (migration 0036). Kept
  /// distinct from ordinary expenses and from profit distribution.
  final bool isProLabore;

  /// Department/project this entry is booked against (migration 0040). Null
  /// unless the company uses cost centres.
  final String? costCenterId;

  /// Position in the approval flow (migration 0041).
  final ExpenseApproval approval;
  final DateTime? submittedAt;
  final String? approvedBy;
  final DateTime? approvedAt;

  /// Why the approver turned it down — always set when [approval] is
  /// `rejected`, since `company_expense_reject` requires a reason.
  final String? rejectionReason;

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
      paymentMethod: PaymentMethod.fromName(map['payment_method'] as String?),
      isProLabore: (map['is_pro_labore'] as bool?) ?? false,
      costCenterId: map['cost_center_id'] as String?,
      approval: ExpenseApproval.fromName(map['approval_status'] as String?),
      submittedAt: _timestamp(map['submitted_at']),
      approvedBy: map['approved_by'] as String?,
      approvedAt: _timestamp(map['approved_at']),
      rejectionReason: map['rejection_reason'] as String?,
    );
  }

  /// Parses a nullable `timestamptz`. Rows written before 0041 simply have no
  /// value, so an absent key is normal rather than an error.
  static DateTime? _timestamp(Object? raw) {
    if (raw is! String || raw.isEmpty) return null;
    return DateTime.tryParse(raw);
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
    PaymentMethod? paymentMethod,
    bool isProLabore = false,
    String? costCenterId,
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
      'payment_method': ?paymentMethod?.name,
      'is_pro_labore': isProLabore,
      'cost_center_id': ?costCenterId,
      // `approval_status` is deliberately absent: it defaults to 'none' and only
      // `company_expense_submit` may move it. A client that could set it here
      // could approve its own spending.
    };
  }
}
