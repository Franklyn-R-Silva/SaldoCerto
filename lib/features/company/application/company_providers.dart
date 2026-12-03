// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Project imports:
import 'package:saldocerto/core/formatting/month_range.dart';
import 'package:saldocerto/core/session/app_context.dart';
import 'package:saldocerto/core/supabase/supabase_providers.dart';
import 'package:saldocerto/features/company/application/company_categories_controller.dart';
import 'package:saldocerto/features/company/data/company_approval_repository.dart';
import 'package:saldocerto/features/company/data/company_cost_center_repository.dart';
import 'package:saldocerto/features/company/data/company_repository.dart';
import 'package:saldocerto/features/company/data/company_tax_rate_repository.dart';
import 'package:saldocerto/features/company/data/company_transaction_repository.dart';
import 'package:saldocerto/features/company/domain/models/company.dart';
import 'package:saldocerto/features/company/domain/models/company_cash_flow.dart';
import 'package:saldocerto/features/company/domain/models/company_category_spend.dart';
import 'package:saldocerto/features/company/domain/models/company_cost_center.dart';
import 'package:saldocerto/features/company/domain/models/company_tax_rate.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';
import 'package:saldocerto/features/transactions/application/transactions_controller.dart' show selectedMonthProvider;
import 'package:saldocerto/features/transactions/domain/models/transaction.dart' show TxType;

/// Companies the signed-in user belongs to. Re-keyed on the account so it never
/// serves the previous user's companies after a log-out → log-in.
final myCompaniesProvider = FutureProvider<List<Company>>((ref) {
  ref.watch(authUserIdProvider);
  return ref.watch(companyRepositoryProvider).fetchMyCompanies();
});

/// The company whose books are currently open, or null when in personal mode or
/// before the list has loaded.
final activeCompanyProvider = Provider<Company?>((ref) {
  final id = ref.watch(activeContextProvider).companyId;
  if (id == null) return null;
  final companies = ref.watch(myCompaniesProvider).asData?.value ?? const [];
  for (final c in companies) {
    if (c.id == id) return c;
  }
  return null;
});

/// The active company's ledger for the selected month. Watches both re-keying
/// axes (account + active context) plus the month, so it refetches whenever any
/// of them changes and never mixes personal ↔ company or company A ↔ company B.
final companyTransactionsControllerProvider = AsyncNotifierProvider<CompanyTransactionsController, List<CompanyTx>>(
  CompanyTransactionsController.new,
);

class CompanyTransactionsController extends AsyncNotifier<List<CompanyTx>> {
  CompanyTransactionRepository get _repo => ref.read(companyTransactionRepositoryProvider);

  String? get _companyId => ref.read(activeContextProvider).companyId;

  @override
  Future<List<CompanyTx>> build() {
    ref.watch(authUserIdProvider);
    final companyId = ref.watch(activeContextProvider).companyId;
    final month = ref.watch(selectedMonthProvider);
    if (companyId == null) return Future.value(const []);
    return _repo.fetchForMonth(companyId, MonthRange(month));
  }

  Future<String> add({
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
  }) async {
    final companyId = _companyId;
    if (companyId == null) {
      throw StateError('No active company to post the entry to.');
    }
    final id = await _repo.add(
      companyId: companyId,
      categoryId: categoryId,
      amount: amount,
      description: description,
      occurredOn: occurredOn,
      type: type,
      dueDate: dueDate,
      status: status,
      paymentMethod: paymentMethod,
      isProLabore: isProLabore,
      costCenterId: costCenterId,
    );
    await _reload();
    return id;
  }

  Future<void> edit({
    required String id,
    String? categoryId,
    required double amount,
    required String description,
    required DateTime occurredOn,
    required TxType type,
    DateTime? dueDate,
    CompanyTxStatus status = CompanyTxStatus.settled,
    PaymentMethod? paymentMethod,
    bool isProLabore = false,
    String? costCenterId,
  }) async {
    await _repo.update(
      id: id,
      categoryId: categoryId,
      amount: amount,
      description: description,
      occurredOn: occurredOn,
      type: type,
      dueDate: dueDate,
      status: status,
      paymentMethod: paymentMethod,
      isProLabore: isProLabore,
      costCenterId: costCenterId,
    );
    ref.invalidate(companyPendingProvider);
    await _reload();
  }

  Future<void> settle(String id) async {
    await _repo.settle(id);
    ref.invalidate(companyPendingProvider);
    await _reload();
  }

  Future<void> remove(String id) async {
    await _repo.delete(id);
    ref.invalidate(companyPendingProvider);
    await _reload();
  }

  Future<void> _reload() async {
    final companyId = _companyId;
    final month = ref.read(selectedMonthProvider);
    if (companyId == null) return;
    state = await AsyncValue.guard(() => _repo.fetchForMonth(companyId, MonthRange(month)));
  }
}

// --- Cost centres (migration 0040) ------------------------------------------

/// Cost centres of the active company. Re-keyed on both the account and the
/// active company, so switching either never serves the previous one's list.
final companyCostCentersProvider = FutureProvider<List<CompanyCostCenter>>((ref) {
  ref.watch(authUserIdProvider);
  final cid = ref.watch(activeContextProvider).companyId;
  if (cid == null) return Future.value(const []);
  return ref.watch(companyCostCenterRepositoryProvider).fetchForCompany(cid);
});

/// Only what a new entry may be booked against. A deactivated centre stays on
/// the entries that already reference it — history must not change — but is
/// kept out of the picker.
final activeCostCentersProvider = Provider<List<CompanyCostCenter>>((ref) {
  final all = ref.watch(companyCostCentersProvider).asData?.value ?? const [];
  return [
    for (final c in all)
      if (c.active) c,
  ];
});

/// Looks a cost centre up by id, including inactive ones, so an existing entry
/// can still display the centre it was booked against.
final costCenterByIdProvider = Provider.family<CompanyCostCenter?, String?>((ref, id) {
  if (id == null) return null;
  final all = ref.watch(companyCostCentersProvider).asData?.value ?? const [];
  for (final c in all) {
    if (c.id == id) return c;
  }
  return null;
});

// --- Approval flow (migration 0041) -----------------------------------------

/// Expenses waiting on the signed-in user's decision. The server decides what
/// belongs here — the reporting line and the spending limit are applied by
/// `company_expenses_to_approve`, never recomputed on the client.
final companyPendingApprovalsProvider = FutureProvider<List<CompanyTx>>((ref) {
  ref.watch(authUserIdProvider);
  final cid = ref.watch(activeContextProvider).companyId;
  if (cid == null) return Future.value(const []);
  return ref.watch(companyApprovalRepositoryProvider).pendingApprovals(cid);
});

/// How many decisions are pending — drives the badge in the drawer.
final companyPendingApprovalCountProvider = Provider<int>((ref) {
  return ref.watch(companyPendingApprovalsProvider).asData?.value.length ?? 0;
});

/// The signed-in user's own expenses that are somewhere in the flow.
final companyMyExpensesInFlowProvider = FutureProvider<List<CompanyTx>>((ref) {
  ref.watch(authUserIdProvider);
  final cid = ref.watch(activeContextProvider).companyId;
  if (cid == null) return Future.value(const []);
  return ref.watch(companyApprovalRepositoryProvider).myExpensesInFlow(cid);
});

/// Pending payables/receivables of the active company (all months).
final companyPendingProvider = FutureProvider<List<CompanyTx>>((ref) {
  ref.watch(authUserIdProvider);
  final companyId = ref.watch(activeContextProvider).companyId;
  if (companyId == null) return Future.value(const []);
  return ref.watch(companyTransactionRepositoryProvider).fetchPending(companyId);
});

/// Aging of the active company's open items: total to pay, total to receive and
/// the slice of each already past its due date, separating an old unpaid item
/// from what is merely upcoming instead of lumping every month together.
///
/// The overdue figures are split by direction on purpose. A bill the company
/// failed to pay and an invoice a customer failed to pay are opposite problems:
/// one is a debt in arrears, the other is money owed TO the company. Summing
/// them produced an alarming "Vencidas" total for a company that owed nothing.
typedef CompanyAging = ({double payable, double receivable, double overduePayable, double overdueReceivable});

/// Pure aging computation over [pending], relative to [asOf] (date-only). Kept
/// side-effect free so it is directly unit-testable; the provider feeds it
/// `DateTime.now()`.
CompanyAging computeCompanyAging(List<CompanyTx> pending, DateTime asOf) {
  final today = DateTime(asOf.year, asOf.month, asOf.day);
  var payable = 0.0, receivable = 0.0, overduePayable = 0.0, overdueReceivable = 0.0;
  for (final t in pending) {
    final due = t.dueDate;
    final isOverdue = due != null && due.isBefore(today);
    if (t.isExpense) {
      payable += t.amount;
      if (isOverdue) overduePayable += t.amount;
    } else {
      receivable += t.amount;
      if (isOverdue) overdueReceivable += t.amount;
    }
  }
  return (
    payable: payable,
    receivable: receivable,
    overduePayable: overduePayable,
    overdueReceivable: overdueReceivable,
  );
}

final companyAgingProvider = Provider<CompanyAging>((ref) {
  final pending = ref.watch(companyPendingProvider).asData?.value ?? const [];
  return computeCompanyAging(pending, DateTime.now());
});

/// Projected cash flow of the active company's open items, bucketed by due-date
/// horizon (overdue / 7d / 30d / later / no date) relative to today. A planning
/// hint drawn from the same pending payables/receivables as the aging figure.
final companyCashFlowProvider = Provider<CashFlowProjection>((ref) {
  final pending = ref.watch(companyPendingProvider).asData?.value ?? const [];
  return projectCashFlow(pending, DateTime.now());
});

/// Year-to-date revenue and a run-rate annual projection: instead of naively
/// multiplying one month by 12, it averages the revenue booked so far this year
/// over the months elapsed and scales that to 12. `monthsElapsed` is the number
/// of calendar months from January through the selected month (min 1).
typedef RevenueProjection = ({double ytdRevenue, int monthsElapsed, double projectedAnnual});

/// Pure projection so it is unit-testable without a container. [monthsElapsed]
/// is clamped to at least 1 to avoid a divide-by-zero.
RevenueProjection projectAnnualRevenue(double ytdRevenue, int monthsElapsed) {
  final months = monthsElapsed <= 0 ? 1 : monthsElapsed;
  return (ytdRevenue: ytdRevenue, monthsElapsed: months, projectedAnnual: ytdRevenue / months * 12);
}

/// How many months of real data the year containing [selected] has, as of
/// [now] — the denominator for the run-rate projection.
///
/// A past year is already complete (12), so viewing e.g. March of last year no
/// longer divides a full year's revenue by 3 and multiplies by 12 (a 4× overshoot
/// — the Phase 1 bug). The current year counts January through the earlier of the
/// selected or current month, so a settled month in the past scales from its own
/// partial YTD while a not-yet-reached month is capped at today. A future year
/// hasn't started (1; revenue is 0 then anyway).
int monthsElapsedFor(DateTime selected, DateTime now) {
  if (selected.year < now.year) return 12;
  if (selected.year > now.year) return 1;
  return selected.month < now.month ? selected.month : now.month;
}

/// The last month of the revenue window that feeds the projection — the
/// numerator's counterpart to [monthsElapsedFor]'s denominator. The two MUST
/// span the same months, or the run rate is computed over a period the revenue
/// never covered.
///
/// For a finished year that means December, not the selected month: reading
/// only January–March of 2025 while dividing by 12 reported a quarter's takings
/// as the whole year. Otherwise the window ends at the selected month, which
/// [monthsElapsedFor] already caps at today.
DateTime revenueWindowMonth(DateTime selected, DateTime now) =>
    selected.year < now.year ? DateTime(selected.year, 12, 1) : selected;

/// Settled income booked from January through the selected month, projected to
/// a full year. Re-keyed on account + active context + month.
///
/// Numerator and denominator must cover the SAME span. `monthsElapsedFor`
/// returns 12 for a year that is already over, so for a past year the window is
/// widened to December — otherwise the year's Jan–March revenue was divided by
/// 12 and multiplied by 12, reporting a quarter's takings as the annual figure.
final companyRevenueProjectionProvider = FutureProvider<RevenueProjection>((ref) async {
  ref.watch(authUserIdProvider);
  final companyId = ref.watch(activeContextProvider).companyId;
  final month = ref.watch(selectedMonthProvider);
  final now = DateTime.now();
  final months = monthsElapsedFor(month, now);
  if (companyId == null) return projectAnnualRevenue(0, months);
  // A finished year has nothing left to project: read all 12 of its months so
  // the "projection" is simply what the company actually booked that year.
  final asOf = revenueWindowMonth(month, now);
  final ytd = await ref.watch(companyTransactionRepositoryProvider).fetchSettledIncomeYtd(companyId, asOf);
  final revenue = ytd.fold<double>(0, (sum, t) => sum + t.amount);
  return projectAnnualRevenue(revenue, months);
});

// --- Derived dashboard values (settled entries in the selected month) --------

List<CompanyTx> _settledMonthTx(Ref ref) {
  final txs = ref.watch(companyTransactionsControllerProvider).asData?.value ?? const [];
  return [
    for (final t in txs)
      if (!t.isPending) t,
  ];
}

/// Money in this month (settled income).
final companyIncomeProvider = Provider<double>((ref) {
  return _settledMonthTx(ref).where((t) => t.isIncome).fold<double>(0, (sum, t) => sum + t.amount);
});

/// Money out this month (settled expenses).
final companyExpenseProvider = Provider<double>((ref) {
  return _settledMonthTx(ref).where((t) => t.isExpense).fold<double>(0, (sum, t) => sum + t.amount);
});

/// Owner's pay (pró-labore) withdrawn this month (settled expenses flagged as pró-labore).
/// Shown apart from ordinary expenses because it carries INSS/IRRF effects and
/// is distinct from a profit distribution.
final companyProLaboreProvider = Provider<double>((ref) {
  return _settledMonthTx(ref).where((t) => t.isExpense && t.isProLabore).fold<double>(0, (sum, t) => sum + t.amount);
});

/// Spent-per-category for the selected month (settled expenses), joined to the
/// active company's categories and sorted by spend. Drives the per-category
/// limit bars on the categories screen.
final companyCategorySpendProvider = Provider<List<CompanyCategorySpend>>((ref) {
  final cats = ref.watch(companyCategoriesControllerProvider).asData?.value ?? const [];
  return buildCategorySpend(cats, _settledMonthTx(ref));
});

/// Operating result this month (income − expense) — the profit/margin figure.
final companyNetProvider = Provider<double>((ref) {
  return ref.watch(companyIncomeProvider) - ref.watch(companyExpenseProvider);
});

/// Profit margin over revenue (0 when there is no revenue).
final companyMarginProvider = Provider<double>((ref) {
  final income = ref.watch(companyIncomeProvider);
  if (income <= 0) return 0;
  return ref.watch(companyNetProvider) / income;
});

/// A rough revenue/tax snapshot for the active company's regime.
///
/// Approximation (labeled as such in the UI): projects annual revenue from the
/// year-to-date run rate against the regime's yearly ceiling, and estimates a
/// tax reserve. NOT an official tax calculation — a planning hint only.
class CompanyBilling {
  const CompanyBilling({
    required this.regime,
    required this.monthRevenue,
    required this.annualizedRevenue,
    required this.annualCeiling,
    required this.taxReserve,
    this.monthlyDas = 0,
  });

  final TaxRegime regime;
  final double monthRevenue;
  final double annualizedRevenue;

  /// Yearly revenue ceiling for the regime, or null when not applicable.
  final double? annualCeiling;

  /// Estimated amount to set aside for taxes this month (rough).
  final double taxReserve;

  /// Fixed monthly tax in BRL (the MEI DAS); 0 for percentage-based regimes.
  final double monthlyDas;

  double get ceilingUsage =>
      (annualCeiling == null || annualCeiling! <= 0) ? 0 : (annualizedRevenue / annualCeiling!).clamp(0.0, 1.0);
}

/// Active tax-rate estimates by regime. A DB row (migration 0035) overrides the
/// built-in fallback via [taxRateFor]; reference data, so a plain FutureProvider.
final companyTaxRatesProvider = FutureProvider<Map<TaxRegime, CompanyTaxRate>>((ref) async {
  final rows = await ref.watch(companyTaxRateRepositoryProvider).fetchActive();
  return {for (final r in rows) r.regime: r};
});

final companyBillingProvider = Provider<CompanyBilling>((ref) {
  final regime = ref.watch(activeCompanyProvider)?.taxRegime ?? TaxRegime.none;
  final monthRevenue = ref.watch(companyIncomeProvider);
  // Project from the year-to-date run rate; fall back to month × 12 while the
  // projection is still loading so the card never shows a blank ceiling.
  final projection = ref.watch(companyRevenueProjectionProvider).asData?.value;
  final annualized = projection?.projectedAnnual ?? (monthRevenue * 12);
  // The regime's estimate comes from `company_tax_rates` when present, else the
  // built-in fallback. Still an ESTIMATE (labeled in the UI): MEI pays a fixed
  // monthly DAS (no %), Simples an approximate rate over revenue.
  final rates = ref.watch(companyTaxRatesProvider).asData?.value ?? const <TaxRegime, CompanyTaxRate>{};
  final rate = taxRateFor(regime, rates);
  return CompanyBilling(
    regime: regime,
    monthRevenue: monthRevenue,
    annualizedRevenue: annualized,
    annualCeiling: rate?.annualCeiling,
    taxReserve: rate == null ? 0.0 : monthRevenue * rate.rate,
    monthlyDas: rate?.monthlyFixed ?? 0.0,
  );
});
