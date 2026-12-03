// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/core/formatting/formatters.dart';
import 'package:saldocerto/features/budget/domain/models/category.dart';
import 'package:saldocerto/features/insights/application/insights_controller.dart';
import 'package:saldocerto/features/profile/domain/models/profile.dart';
import 'package:saldocerto/features/recurring/domain/models/recurring_bill.dart';
import 'package:saldocerto/features/transactions/domain/models/transaction.dart';

final _month = DateTime(2026, 7, 1);

Category _cat(String id, double limit, {CategoryBucket? bucket}) => Category(
      id: id,
      name: 'Mercado',
      colorValue: 0xFF1E8E5A,
      iconKey: 'food',
      monthlyLimit: limit,
      bucket: bucket,
    );

Tx _tx({
  String? categoryId,
  required double amount,
  TxType type = TxType.expense,
}) =>
    Tx(
      id: 't$amount$type',
      categoryId: categoryId,
      amount: amount,
      description: 'x',
      occurredOn: _month,
      type: type,
    );

RecurringBill _bill({
  required int dueDay,
  TxType type = TxType.expense,
  String? categoryId,
}) =>
    RecurringBill(
      id: 'b$dueDay',
      categoryId: categoryId,
      name: 'Conta',
      amount: 100,
      dueDay: dueDay,
      active: true,
      type: type == TxType.income ? 'income' : 'expense',
    );

List<InsightCardData> _run({
  DateTime? now,
  List<Tx> txs = const [],
  List<Category> categories = const [],
  List<RecurringBill> bills = const [],
  Profile? profile,
  Map<String, double> rollover = const {},
}) =>
    buildInsights(
      month: _month,
      now: now ?? DateTime(2026, 7, 10, 12),
      txs: txs,
      categories: categories,
      bills: bills,
      profile: profile,
      rollover: rollover,
    );

void main() {
  group('buildInsights — budget limits', () {
    test('spending at or over the limit yields a limitExceeded insight', () {
      final insights = _run(
        categories: [_cat('c1', 100)],
        txs: [_tx(categoryId: 'c1', amount: 120)],
      );
      expect(insights.single.type, InsightType.limitExceeded);
      expect(insights.single.id, 'limit_exceeded_c1');
      expect(insights.single.severity, InsightSeverity.warning);
    });

    test('spending ≥80% but under the limit yields a limitWarning', () {
      final insights = _run(
        categories: [_cat('c1', 100)],
        txs: [_tx(categoryId: 'c1', amount: 85)],
      );
      expect(insights.single.type, InsightType.limitWarning);
      expect(insights.single.percent, 85);
    });

    test('income in a category never counts toward its spending', () {
      final insights = _run(
        categories: [_cat('c1', 100)],
        txs: [_tx(categoryId: 'c1', amount: 500, type: TxType.income)],
      );
      // No spending, no income baseline → only the fallback.
      expect(insights.single.type, InsightType.allGood);
    });

    test('a fixed bill in the category counts toward its limit (matches '
        'the dashboard, which sums transactions + active fixed bills)', () {
      // Category limit 100, no transactions, one R\$100 fixed bill in it.
      final insights = _run(
        categories: [_cat('c1', 100)],
        bills: [_bill(dueDay: 5, categoryId: 'c1')],
      );
      expect(
        insights.any((i) =>
            i.type == InsightType.limitExceeded && i.id == 'limit_exceeded_c1'),
        isTrue,
      );
    });

    test('rollover expands the budget, so the assistant no longer contradicts '
        'the dashboard', () {
      // Regression: limit 500 + leftover 200 = 700 available; spending 600 stays
      // WITHIN the budget (CategorySpend.overBudget == false). Measuring against the
      // raw limit flagged "limit exceeded" for the same spend the budget card
      // showed in green.
      final insights = _run(
        categories: [_cat('c1', 500)],
        txs: [_tx(categoryId: 'c1', amount: 600)],
        rollover: const {'c1': 200},
      );
      expect(insights.any((i) => i.type == InsightType.limitExceeded), isFalse);
      // 600/700 = 86% → approaching-limit alert, the same one the dashboard shows.
      expect(insights.single.type, InsightType.limitWarning);
      expect(insights.single.percent, 86);
    });

    test('rollover still lets a genuine overshoot through', () {
      // 500 + 200 = 700 available; 800 really goes over.
      final insights = _run(
        categories: [_cat('c1', 500)],
        txs: [_tx(categoryId: 'c1', amount: 800)],
        rollover: const {'c1': 200},
      );
      final card = insights.firstWhere((i) => i.id == 'limit_exceeded_c1');
      expect(card.type, InsightType.limitExceeded);
      // The reported cap is the effective one (700), not the raw limit (500).
      expect(card.amount2, Formatters.money(700));
    });
  });

  group('buildInsights — upcoming bills', () {
    test('an expense due within 5 days of today is surfaced', () {
      final insights = _run(
        now: DateTime(2026, 7, 10, 12),
        bills: [_bill(dueDay: 12)],
      );
      final upcoming =
          insights.where((i) => i.type == InsightType.upcomingBills).toList();
      expect(upcoming.single.count, 1);
    });

    test('a bill more than 5 days out is not surfaced', () {
      final insights = _run(
        now: DateTime(2026, 7, 10, 12),
        bills: [_bill(dueDay: 20)],
      );
      expect(insights.any((i) => i.type == InsightType.upcomingBills), isFalse);
    });

    test('recurring income is not treated as an upcoming payable', () {
      final insights = _run(
        now: DateTime(2026, 7, 10, 12),
        bills: [_bill(dueDay: 12, type: TxType.income)],
      );
      expect(insights.any((i) => i.type == InsightType.upcomingBills), isFalse);
    });
  });

  group('buildInsights — cashflow', () {
    test('expenses above income yield expenseOverIncome', () {
      final insights = _run(
        txs: [
          _tx(amount: 1500),
          _tx(amount: 1000, type: TxType.income),
        ],
      );
      expect(
        insights.any((i) => i.type == InsightType.expenseOverIncome),
        isTrue,
      );
    });

    test('spending ≤70% of income yields healthySavings', () {
      final insights = _run(
        txs: [
          _tx(amount: 600),
          _tx(amount: 1000, type: TxType.income),
        ],
      );
      final healthy =
          insights.singleWhere((i) => i.type == InsightType.healthySavings);
      expect(healthy.percent, 60);
    });

    test('salary is used as the income baseline when there is no income tx', () {
      final insights = _run(
        txs: [_tx(amount: 2000)],
        profile: const Profile(id: 'u', monthlySalary: 1000),
      );
      expect(
        insights.any((i) => i.type == InsightType.expenseOverIncome),
        isTrue,
      );
    });

    test('salary is NOT dropped when a small income tx is also present '
        '(no false over-income alarm)', () {
      // Regression: the old `income txns OR salary` rule made a R\$50 gift drop
      // a R\$3000 salary, firing a false "expenses above income" alarm.
      final insights = _run(
        txs: [_tx(amount: 1500), _tx(amount: 50, type: TxType.income)],
        profile: const Profile(id: 'u', monthlySalary: 3000),
      );
      expect(
        insights.any((i) => i.type == InsightType.expenseOverIncome),
        isFalse,
      );
    });

    test('active fixed bills count on the expense side (matches the dashboard)',
        () {
      // salary 1000; a 950 expense alone is under income, but a 100 fixed bill
      // pushes total expense to 1050 → over income.
      final withBill = _run(
        txs: [_tx(amount: 950)],
        bills: [_bill(dueDay: 5)],
        profile: const Profile(id: 'u', monthlySalary: 1000),
      );
      expect(withBill.any((i) => i.type == InsightType.expenseOverIncome),
          isTrue);

      final withoutBill = _run(
        txs: [_tx(amount: 950)],
        profile: const Profile(id: 'u', monthlySalary: 1000),
      );
      expect(withoutBill.any((i) => i.type == InsightType.expenseOverIncome),
          isFalse);
    });
  });

  group('buildInsights — savings rate', () {
    test('saving only 0-10% of income yields a lowSavings nudge', () {
      // Expense 950 of a 1000 salary → saved 5%.
      final insights = _run(
        txs: [_tx(amount: 950)],
        profile: const Profile(id: 'u', monthlySalary: 1000),
      );
      final low = insights.singleWhere((i) => i.type == InsightType.lowSavings);
      expect(low.percent, 5);
      expect(low.severity, InsightSeverity.info);
    });
  });

  group('buildInsights — 50/30/20 buckets', () {
    test('warns when the Wants bucket is over its 30% target', () {
      final insights = _run(
        categories: [_cat('w', 0, bucket: CategoryBucket.wants)],
        txs: [_tx(categoryId: 'w', amount: 400)], // 40% of a 1000 income
        profile: const Profile(id: 'u', monthlySalary: 1000),
      );
      final b =
          insights.singleWhere((i) => i.type == InsightType.bucketOverTarget);
      expect(b.bucket, CategoryBucket.wants);
      expect(b.percent, 40); // 400 / 1000
      expect(b.count, 30); // 30% target
      expect(b.severity, InsightSeverity.warning);
    });

    test('never flags Savings for being over 20% (saving more is good)', () {
      final insights = _run(
        categories: [_cat('s', 0, bucket: CategoryBucket.savings)],
        txs: [_tx(categoryId: 's', amount: 500)], // 50% into savings
        profile: const Profile(id: 'u', monthlySalary: 1000),
      );
      expect(
          insights.any((i) => i.type == InsightType.bucketOverTarget), isFalse);
    });

    test('no bucket insight when the user does not classify categories', () {
      final insights = _run(
        categories: [_cat('c', 0)], // no bucket → method not in use
        txs: [_tx(categoryId: 'c', amount: 900)],
        profile: const Profile(id: 'u', monthlySalary: 1000),
      );
      expect(
          insights.any((i) => i.type == InsightType.bucketOverTarget), isFalse);
    });
  });

  group('buildInsights — duplicate income', () {
    test('recurring income close to the salary is flagged', () {
      final insights = _run(
        bills: [_bill(dueDay: 5, type: TxType.income)], // R\$100 recurring income
        profile: const Profile(id: 'u', monthlySalary: 100),
      );
      final dup =
          insights.singleWhere((i) => i.type == InsightType.duplicateIncome);
      expect(dup.severity, InsightSeverity.info);
    });

    test('a recurring income far from the salary is not flagged', () {
      final insights = _run(
        bills: [_bill(dueDay: 5, type: TxType.income)], // R\$100
        profile: const Profile(id: 'u', monthlySalary: 3000),
      );
      expect(
          insights.any((i) => i.type == InsightType.duplicateIncome), isFalse);
    });
  });

  group('buildInsights — atypical expense', () {
    test('a purchase ≥3× the category average is flagged', () {
      final insights = _run(
        categories: [_cat('c1', 0)], // no limit → no limit insight
        txs: [
          _tx(categoryId: 'c1', amount: 10),
          _tx(categoryId: 'c1', amount: 20),
          _tx(categoryId: 'c1', amount: 30),
          _tx(categoryId: 'c1', amount: 200), // avg 65 → 3.08×
        ],
      );
      final a =
          insights.singleWhere((i) => i.type == InsightType.atypicalExpense);
      expect(a.severity, InsightSeverity.warning);
      expect(a.count, 3); // rounded multiple
    });

    test('needs at least 3 expenses in the category', () {
      final insights = _run(
        categories: [_cat('c1', 0)],
        txs: [
          _tx(categoryId: 'c1', amount: 10),
          _tx(categoryId: 'c1', amount: 200), // only 2 txs → not enough
        ],
      );
      expect(
          insights.any((i) => i.type == InsightType.atypicalExpense), isFalse);
    });

    test('a purchase under 3× the average is not flagged', () {
      final insights = _run(
        categories: [_cat('c1', 0)],
        txs: [
          _tx(categoryId: 'c1', amount: 40),
          _tx(categoryId: 'c1', amount: 50),
          _tx(categoryId: 'c1', amount: 60),
          _tx(categoryId: 'c1', amount: 90), // avg 60 → 1.5×
        ],
      );
      expect(
          insights.any((i) => i.type == InsightType.atypicalExpense), isFalse);
    });
  });

  test('no signals at all falls back to the allGood tip', () {
    expect(_run().single.type, InsightType.allGood);
  });
}
