// Project imports:
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

/// One time-horizon bucket of the projected cash flow: money expected to come
/// in (receivables) and go out (payables) for the pending items whose due date
/// falls in the window.
class CashFlowBucket {
  const CashFlowBucket({this.inflow = 0, this.outflow = 0});

  final double inflow;
  final double outflow;

  double get net => inflow - outflow;
  bool get isEmpty => inflow == 0 && outflow == 0;

  CashFlowBucket _add(CompanyTx t) => t.isIncome
      ? CashFlowBucket(inflow: inflow + t.amount, outflow: outflow)
      : CashFlowBucket(inflow: inflow, outflow: outflow + t.amount);
}

/// Pending payables/receivables grouped into due-date horizons relative to a
/// reference day. A planning hint: it shows when cash is expected to move, not a
/// guaranteed forecast.
class CashFlowProjection {
  const CashFlowProjection({
    required this.overdue,
    required this.next7,
    required this.next30,
    required this.later,
    required this.noDate,
  });

  /// Past due (due date before today) — needs attention now.
  final CashFlowBucket overdue;

  /// Due today through 7 days out.
  final CashFlowBucket next7;

  /// Due 8 through 30 days out.
  final CashFlowBucket next30;

  /// Due more than 30 days out.
  final CashFlowBucket later;

  /// Pending items with no due date set.
  final CashFlowBucket noDate;

  double get netTotal => overdue.net + next7.net + next30.net + later.net + noDate.net;
}

/// Buckets [pending] items by their due date relative to [asOf] (date-only).
/// Pure and side-effect free so it is directly unit-testable; the provider
/// feeds it `DateTime.now()`.
CashFlowProjection projectCashFlow(List<CompanyTx> pending, DateTime asOf) {
  final today = DateTime(asOf.year, asOf.month, asOf.day);
  final in7 = today.add(const Duration(days: 7));
  final in30 = today.add(const Duration(days: 30));

  var overdue = const CashFlowBucket();
  var next7 = const CashFlowBucket();
  var next30 = const CashFlowBucket();
  var later = const CashFlowBucket();
  var noDate = const CashFlowBucket();

  for (final t in pending) {
    final due = t.dueDate;
    if (due == null) {
      noDate = noDate._add(t);
      continue;
    }
    final d = DateTime(due.year, due.month, due.day);
    if (d.isBefore(today)) {
      overdue = overdue._add(t);
    } else if (!d.isAfter(in7)) {
      next7 = next7._add(t);
    } else if (!d.isAfter(in30)) {
      next30 = next30._add(t);
    } else {
      later = later._add(t);
    }
  }

  return CashFlowProjection(overdue: overdue, next7: next7, next30: next30, later: later, noDate: noDate);
}
