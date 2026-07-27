/// One step in an expense's approval history (mirrors `company_expense_events`,
/// migration 0041).
enum ExpenseEventAction {
  submitted,
  approved,
  rejected,
  paid,
  reopened;

  static ExpenseEventAction fromName(String? raw) => switch (raw) {
        'approved' => ExpenseEventAction.approved,
        'rejected' => ExpenseEventAction.rejected,
        'paid' => ExpenseEventAction.paid,
        'reopened' => ExpenseEventAction.reopened,
        _ => ExpenseEventAction.submitted,
      };
}

/// An append-only audit entry. The client can only ever read these — the table
/// has no insert/update/delete policy, so the only writers are the
/// `company_expense_*` functions.
class CompanyExpenseEvent {
  const CompanyExpenseEvent({
    required this.id,
    required this.expenseId,
    required this.action,
    required this.createdAt,
    this.actorId,
    this.note,
  });

  final String id;
  final String expenseId;
  final ExpenseEventAction action;
  final DateTime createdAt;

  /// Null when the actor's account was deleted (`on delete set null`).
  final String? actorId;

  /// Approver's comment, or the rejection reason.
  final String? note;

  factory CompanyExpenseEvent.fromMap(Map<String, dynamic> map) {
    return CompanyExpenseEvent(
      id: map['id'] as String,
      expenseId: map['expense_id'] as String,
      action: ExpenseEventAction.fromName(map['action'] as String?),
      createdAt: DateTime.tryParse((map['created_at'] as String?) ?? '') ??
          DateTime.now(),
      actorId: map['actor_id'] as String?,
      note: map['note'] as String?,
    );
  }
}
