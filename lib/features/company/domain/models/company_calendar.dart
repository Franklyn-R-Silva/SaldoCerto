// Project imports:
import 'package:saldocerto/features/company/domain/models/company_recurring_bill.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

/// Day-cell markers for the company calendar grid: which coloured dots a given
/// day should show. Mirrors the personal calendar's income/expense/bill dots but
/// over company data (settled ledger entries + pending due dates + recurring
/// bill due days).
class CompanyCalendarDay {
  const CompanyCalendarDay({this.hasIncome = false, this.hasExpense = false, this.hasDue = false});

  /// A settled income was booked on this day.
  final bool hasIncome;

  /// A settled expense was booked on this day.
  final bool hasExpense;

  /// A pending payable/receivable or an active recurring bill falls due today.
  final bool hasDue;
}

/// Pure computation of the per-day markers for [month]'s grid. Kept side-effect
/// free so it is directly unit-testable (the screen passes it the providers'
/// current values). Only days with at least one marker are present in the map.
///
/// Business rules (company-scoped, differs from the personal calendar):
///  * settled entries mark income/expense on their `occurredOn` day,
///  * pending entries mark a "due" dot on their `dueDate` day,
///  * active recurring bills mark a "due" dot on their due day (clamped to the
///    month length, so day 31 lands on the last day of a shorter month).
Map<int, CompanyCalendarDay> buildCompanyCalendar(
  List<CompanyTx> txs,
  List<CompanyRecurringBill> bills,
  DateTime month,
) {
  final daysInMonth = DateTime(month.year, month.month + 1, 0).day;
  final income = <int>{};
  final expense = <int>{};
  final due = <int>{};

  for (final t in txs) {
    final on = t.occurredOn;
    if (!t.isPending && on.year == month.year && on.month == month.month) {
      if (t.isIncome) {
        income.add(on.day);
      } else {
        expense.add(on.day);
      }
    }
    final d = t.dueDate;
    if (t.isPending && d != null && d.year == month.year && d.month == month.month) {
      due.add(d.day);
    }
  }

  for (final b in bills) {
    if (!b.active) continue;
    due.add(b.dueDay <= daysInMonth ? b.dueDay : daysInMonth);
  }

  return {
    for (var day = 1; day <= daysInMonth; day++)
      if (income.contains(day) || expense.contains(day) || due.contains(day))
        day: CompanyCalendarDay(
          hasIncome: income.contains(day),
          hasExpense: expense.contains(day),
          hasDue: due.contains(day),
        ),
  };
}
