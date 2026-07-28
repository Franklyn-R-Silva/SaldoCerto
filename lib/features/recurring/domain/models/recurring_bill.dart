// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';

/// A fixed monthly bill (rent, subscription, financing…) due on a given day.
///
/// A bill is either **permanent** ([totalMonths] == null) — active every month
/// until paused/removed — or **period-bound** — active only for [totalMonths]
/// months counting from [startMonth] (e.g. a 12-month financing).
class RecurringBill {
  const RecurringBill({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.amount,
    required this.dueDay,
    required this.active,
    this.type = 'expense',
    this.startMonth,
    this.totalMonths,
  });

  final String id;
  final String? categoryId;
  final String name;
  final double amount;
  final int dueDay; // 1..31
  final bool active; // manual pause
  final String type; // 'expense' (outflow) | 'income' (recurring inflow)
  final DateTime? startMonth; // first-of-month; used by period bills
  final int? totalMonths; // null = permanent

  bool get isPeriod => totalMonths != null;
  // Positive check: an unknown/corrupt type is neither expense nor income,
  // rather than being silently counted as an expense (a `!= 'income'` test would
  // sweep any future/garbage type into the fixed-expense totals).
  bool get isExpense => type == 'expense';
  bool get isIncome => type == 'income';

  static int _monthIndex(DateTime d) => d.year * 12 + (d.month - 1);

  /// Whether this bill counts in [month] (respecting pause, [startMonth] and
  /// the period).
  ///
  /// A bill never counts BEFORE its start month — permanent ones included.
  /// Until migration 0042 a permanent bill carried no start at all, so it
  /// applied to every month in history: browsing to a past month debited bills
  /// the user had not yet created, which also skewed the 6-month trend, the
  /// emergency-reserve average and — worst — the rollover baseline, inflating
  /// last month's spend and cancelling a leftover the user had really earned.
  ///
  /// A row with no [startMonth] (pre-0042 data, before the backfill runs) keeps
  /// the old always-on behaviour instead of disappearing from the dashboard.
  bool isActiveInMonth(DateTime month) {
    if (!active) return false;
    final start = startMonth;
    if (start == null) return true; // unknown start: assume it always applied
    final mi = _monthIndex(month);
    final si = _monthIndex(start);
    if (mi < si) return false;
    final total = totalMonths;
    return total == null || mi < si + total; // permanent has no end
  }

  /// 1-based parcel number for [month] on a period bill, or null.
  int? installmentNumberFor(DateTime month) {
    if (!isPeriod || startMonth == null) return null;
    final n = _monthIndex(month) - _monthIndex(startMonth!) + 1;
    return (n >= 1 && n <= totalMonths!) ? n : null;
  }

  /// Last month the bill is active (inclusive), for period bills.
  DateTime? get endMonth {
    if (!isPeriod || startMonth == null) return null;
    return DateTime(startMonth!.year, startMonth!.month + totalMonths! - 1, 1);
  }

  factory RecurringBill.fromMap(Map<String, dynamic> map) {
    final startRaw = map['start_month'] as String?;
    return RecurringBill(
      id: map['id'] as String,
      categoryId: map['category_id'] as String?,
      name: map['name'] as String,
      amount: (map['amount'] as num).toDouble(),
      dueDay: (map['due_day'] as num?)?.toInt() ?? 1,
      active: (map['active'] as bool?) ?? true,
      type: (map['type'] as String?) ?? 'expense',
      startMonth: startRaw == null ? null : DateTime.parse(startRaw),
      totalMonths: (map['total_months'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> _fields() => {
    'category_id': categoryId,
    'name': name,
    'amount': amount,
    'due_day': dueDay,
    'active': active,
    'type': type,
    'start_month': startMonth == null ? null : Formatters.isoDate(DateTime(startMonth!.year, startMonth!.month, 1)),
    'total_months': totalMonths,
  };

  Map<String, dynamic> toInsert(String userId) => {'user_id': userId, ..._fields()};

  Map<String, dynamic> toUpdate() => _fields();

  RecurringBill copyWith({
    String? categoryId,
    String? name,
    double? amount,
    int? dueDay,
    bool? active,
    String? type,
    DateTime? startMonth,
    int? totalMonths,
    bool clearPeriod = false,
  }) {
    return RecurringBill(
      id: id,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      dueDay: dueDay ?? this.dueDay,
      active: active ?? this.active,
      type: type ?? this.type,
      // Clearing the period only drops the END (totalMonths); the bill stays
      // vigent from the same start month, it just no longer expires.
      startMonth: startMonth ?? this.startMonth,
      totalMonths: clearPeriod ? null : (totalMonths ?? this.totalMonths),
    );
  }
}
