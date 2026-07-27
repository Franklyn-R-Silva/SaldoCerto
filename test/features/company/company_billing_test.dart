// Package imports:
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/application/company_providers.dart';
import 'package:saldocerto/features/company/domain/models/company.dart';
import 'package:saldocerto/features/company/domain/models/company_member.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

import 'package:saldocerto/features/transactions/domain/models/transaction.dart'
    show TxType;

/// A controller stub that yields a fixed list — lets the derived cash-flow /
/// billing providers be tested without hitting Supabase.
class _FakeCompanyTxController extends CompanyTransactionsController {
  _FakeCompanyTxController(this.items);
  final List<CompanyTx> items;
  @override
  Future<List<CompanyTx>> build() async => items;
}

CompanyTx _tx({
  required double amount,
  required TxType type,
  CompanyTxStatus status = CompanyTxStatus.settled,
}) {
  return CompanyTx(
    id: 'id-$amount-${type.name}-${status.name}',
    companyId: 'c1',
    amount: amount,
    occurredOn: DateTime(2026, 7, 10),
    type: type,
    status: status,
  );
}

Future<ProviderContainer> _containerWith({
  required List<CompanyTx> items,
  required TaxRegime regime,
}) async {
  final container = ProviderContainer(overrides: [
    companyTransactionsControllerProvider
        .overrideWith(() => _FakeCompanyTxController(items)),
    activeCompanyProvider.overrideWithValue(
      Company(id: 'c1', ownerId: 'u1', name: 'Acme', taxRegime: regime),
    ),
  ]);
  addTearDown(container.dispose);
  // Resolve the async controller so derived providers see AsyncData, not loading.
  await container.read(companyTransactionsControllerProvider.future);
  return container;
}

void main() {
  group('company domain', () {
    test('Company.fromMap reads the tax regime', () {
      final c = Company.fromMap({
        'id': 'c1',
        'owner_id': 'u1',
        'name': 'Acme',
        'cnpj': null,
        'tax_regime': 'mei',
      });
      expect(c.taxRegime, TaxRegime.mei);
      expect(c.name, 'Acme');
    });

    test('Company.insertMap omits an empty cnpj', () {
      final map = Company.insertMap(
          ownerId: 'u1', name: 'Acme', cnpj: '', taxRegime: TaxRegime.simples);
      expect(map.containsKey('cnpj'), isFalse);
      expect(map['tax_regime'], 'simples');
      expect(map['owner_id'], 'u1');
    });

    test('TaxRegime.fromName falls back to none', () {
      expect(TaxRegime.fromName('simples'), TaxRegime.simples);
      expect(TaxRegime.fromName('mei'), TaxRegime.mei);
      expect(TaxRegime.fromName('bogus'), TaxRegime.none);
      expect(TaxRegime.fromName(null), TaxRegime.none);
    });

    test('CompanyTx.insertMap omits null category and due date', () {
      final map = CompanyTx.insertMap(
        companyId: 'c1',
        createdBy: 'u1',
        amount: 10,
        description: 'x',
        occurredOn: DateTime(2026, 7, 1),
      );
      expect(map.containsKey('category_id'), isFalse);
      expect(map.containsKey('due_date'), isFalse);
      expect(map['status'], 'settled');
    });

    test('CompanyTx.fromMap parses pending payable with due date', () {
      final tx = CompanyTx.fromMap({
        'id': 't1',
        'company_id': 'c1',
        'amount': 250.5,
        'description': 'fornecedor',
        'occurred_on': '2026-07-10',
        'type': 'expense',
        'due_date': '2026-07-20',
        'status': 'pending',
      });
      expect(tx.isPending, isTrue);
      expect(tx.isExpense, isTrue);
      expect(tx.dueDate, DateTime(2026, 7, 20));
      expect(tx.amount, 250.5);
    });

    test('CompanyRole.canManageMembers', () {
      expect(CompanyRole.owner.canManageMembers, isTrue);
      expect(CompanyRole.admin.canManageMembers, isTrue);
      expect(CompanyRole.member.canManageMembers, isFalse);
      expect(CompanyRole.fromName('admin'), CompanyRole.admin);
    });
  });

  group('company cash-flow (settled only)', () {
    test('income/expense/net exclude pending entries', () async {
      final container = await _containerWith(
        regime: TaxRegime.none,
        items: [
          _tx(amount: 1000, type: TxType.income),
          _tx(amount: 400, type: TxType.expense),
          _tx(
              amount: 500,
              type: TxType.income,
              status: CompanyTxStatus.pending), // excluded
        ],
      );
      expect(container.read(companyIncomeProvider), 1000);
      expect(container.read(companyExpenseProvider), 400);
      expect(container.read(companyNetProvider), 600);
      expect(container.read(companyMarginProvider), closeTo(0.6, 1e-9));
    });

    test('margin is zero with no revenue', () async {
      final container = await _containerWith(
        regime: TaxRegime.none,
        items: [_tx(amount: 300, type: TxType.expense)],
      );
      expect(container.read(companyIncomeProvider), 0);
      expect(container.read(companyMarginProvider), 0);
      expect(container.read(companyNetProvider), -300);
    });
  });

  group('company billing snapshot', () {
    test('Simples: 6% reserve, 4.8M ceiling, x12 annualized', () async {
      final container = await _containerWith(
        regime: TaxRegime.simples,
        items: [_tx(amount: 1000, type: TxType.income)],
      );
      final b = container.read(companyBillingProvider);
      expect(b.regime, TaxRegime.simples);
      expect(b.monthRevenue, 1000);
      expect(b.annualizedRevenue, 12000);
      expect(b.annualCeiling, 4800000);
      expect(b.taxReserve, closeTo(60, 1e-9));
      expect(b.ceilingUsage, closeTo(12000 / 4800000, 1e-9));
    });

    test('MEI: no percentage reserve, 81k ceiling', () async {
      final container = await _containerWith(
        regime: TaxRegime.mei,
        items: [_tx(amount: 2000, type: TxType.income)],
      );
      final b = container.read(companyBillingProvider);
      expect(b.annualCeiling, 81000);
      expect(b.taxReserve, 0);
      expect(b.ceilingUsage, closeTo(24000 / 81000, 1e-9));
    });

    test('none: no ceiling, usage zero', () async {
      final container = await _containerWith(
        regime: TaxRegime.none,
        items: [_tx(amount: 5000, type: TxType.income)],
      );
      final b = container.read(companyBillingProvider);
      expect(b.annualCeiling, isNull);
      expect(b.ceilingUsage, 0);
      expect(b.taxReserve, 0);
    });
  });
}
