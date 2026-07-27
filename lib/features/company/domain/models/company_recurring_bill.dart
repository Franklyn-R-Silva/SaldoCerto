// Project imports:
import 'package:saldocerto/features/company/domain/models/company_tx.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart' show TxType;

/// A recurring company bill/receivable that repeats every month on [dueDay].
/// It is a template, not a ledger entry: the user generates a concrete pending
/// `company_transactions` row from it for a given month. Mirrors
/// `company_recurring_bills` (see `supabase/migrations/0030_companies.sql`).
class CompanyRecurringBill {
  const CompanyRecurringBill({
    required this.id,
    required this.companyId,
    this.categoryId,
    required this.name,
    required this.amount,
    this.type = TxType.expense,
    required this.dueDay,
    this.active = true,
  });

  final String id;
  final String companyId;
  final String? categoryId;
  final String name;
  final double amount;
  final TxType type;

  /// Day of the month it falls due (1–31; clamped to the month length when a
  /// concrete date is built — see [recurringDueDate]).
  final int dueDay;
  final bool active;

  bool get isIncome => type == TxType.income;

  factory CompanyRecurringBill.fromMap(Map<String, dynamic> map) {
    return CompanyRecurringBill(
      id: map['id'] as String,
      companyId: map['company_id'] as String,
      categoryId: map['category_id'] as String?,
      name: (map['name'] as String?) ?? '',
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      type: (map['type'] as String?) == 'income' ? TxType.income : TxType.expense,
      dueDay: (map['due_day'] as num?)?.toInt() ?? 1,
      active: (map['active'] as bool?) ?? true,
    );
  }

  static Map<String, dynamic> insertMap({
    required String companyId,
    String? categoryId,
    required String name,
    required double amount,
    TxType type = TxType.expense,
    required int dueDay,
    bool active = true,
  }) {
    return {
      'company_id': companyId,
      'category_id': ?categoryId,
      'name': name,
      'amount': amount,
      'type': type.name,
      'due_day': dueDay,
      'active': active,
    };
  }

  CompanyRecurringBill copyWith({
    String? categoryId,
    String? name,
    double? amount,
    TxType? type,
    int? dueDay,
    bool? active,
  }) {
    return CompanyRecurringBill(
      id: id,
      companyId: companyId,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      type: type ?? this.type,
      dueDay: dueDay ?? this.dueDay,
      active: active ?? this.active,
    );
  }
}

/// The concrete due date of [dueDay] within [month]'s year/month, clamping the
/// day to the month length (e.g. day 31 in February → 28/29) so an out-of-range
/// day never rolls into the next month.
DateTime recurringDueDate(int dueDay, DateTime month) {
  final lastDay = DateTime(month.year, month.month + 1, 0).day;
  final day = dueDay < 1 ? 1 : (dueDay > lastDay ? lastDay : dueDay);
  return DateTime(month.year, month.month, day);
}

/// Which active bills still need a pending entry for [month], given the
/// [existing] ledger entries already in that month. Dedup is by name + amount
/// so re-running "gerar lançamentos" in the same month never double-posts.
List<CompanyRecurringBill> billsToGenerate(List<CompanyRecurringBill> bills, List<CompanyTx> existing) {
  bool alreadyPosted(CompanyRecurringBill b) =>
      existing.any((t) => t.description == b.name && (t.amount - b.amount).abs() < 0.005);
  return [
    for (final b in bills)
      if (b.active && !alreadyPosted(b)) b,
  ];
}
