// Package imports:
import 'package:flutter_test/flutter_test.dart';

// Project imports:
import 'package:saldocerto/features/company/domain/models/company.dart';
import 'package:saldocerto/features/company/domain/models/company_cost_center.dart';
import 'package:saldocerto/features/company/domain/models/company_member.dart';
import 'package:saldocerto/features/company/domain/models/company_tx.dart';

void main() {
  group('CompanyRole', () {
    test('reads the two roles added in migration 0040', () {
      expect(CompanyRole.fromName('gestor'), CompanyRole.gestor);
      expect(CompanyRole.fromName('financeiro'), CompanyRole.financeiro);
    });

    test('an unknown role degrades to the least privileged one', () {
      // A row written by a newer version must never be read as an admin.
      expect(CompanyRole.fromName('superuser'), CompanyRole.member);
      expect(CompanyRole.fromName(null), CompanyRole.member);
    });

    test('permission getters match the SQL policies they mirror', () {
      // `cost centers managed by admins` (0040)
      expect(CompanyRole.financeiro.canManageCostCenters, isTrue);
      expect(CompanyRole.gestor.canManageCostCenters, isFalse);
      // `company_expense_mark_paid` (0041)
      expect(CompanyRole.financeiro.canMarkPaid, isTrue);
      expect(CompanyRole.gestor.canMarkPaid, isFalse);
      // Only the rank-and-file employee cannot approve at all.
      expect(CompanyRole.member.canApprove, isFalse);
      expect(CompanyRole.gestor.canApprove, isTrue);
      // Visibility in hierarchy mode.
      expect(CompanyRole.member.seesAllEntries, isFalse);
      expect(CompanyRole.gestor.seesAllEntries, isFalse);
      expect(CompanyRole.owner.seesAllEntries, isTrue);
    });

    test('managing members stays limited to owner and admin', () {
      expect(CompanyRole.financeiro.canManageMembers, isFalse);
      expect(CompanyRole.admin.canManageMembers, isTrue);
    });
  });

  group('CompanyAccessMode', () {
    test('defaults to flat for anything unrecognised', () {
      // Existing companies have no access_mode until 0040 runs; reading them as
      // `hierarchy` would hide entries their members can see today.
      expect(CompanyAccessMode.fromName(null), CompanyAccessMode.flat);
      expect(CompanyAccessMode.fromName(''), CompanyAccessMode.flat);
      expect(
          CompanyAccessMode.fromName('hierarchy'), CompanyAccessMode.hierarchy);
    });
  });

  group('Company', () {
    Company parse(Map<String, dynamic> extra) => Company.fromMap({
          'id': 'c1',
          'owner_id': 'u1',
          'name': 'Acme Ltda',
          ...extra,
        });

    test('reads the migration 0040 columns', () {
      final company = parse({
        'access_mode': 'hierarchy',
        'require_cost_center': true,
      });
      expect(company.accessMode, CompanyAccessMode.hierarchy);
      expect(company.accessMode.isHierarchy, isTrue);
      expect(company.requireCostCenter, isTrue);
    });

    test('a row from before the migration stays permissive', () {
      final company = parse({});
      expect(company.accessMode, CompanyAccessMode.flat);
      expect(company.requireCostCenter, isFalse);
    });
  });

  group('CompanyCostCenter', () {
    test('label prefixes the accounting code when there is one', () {
      const withCode = CompanyCostCenter(
          id: 'x', companyId: 'c1', name: 'Comercial', code: '1010');
      const withoutCode =
          CompanyCostCenter(id: 'y', companyId: 'c1', name: 'Comercial');
      expect(withCode.label, '1010 — Comercial');
      expect(withoutCode.label, 'Comercial');
    });

    test('a blank code normalises to null', () {
      // Blank strings would collide with each other under the partial unique
      // index on (company_id, code).
      expect(CompanyCostCenter.normalizeCode(''), isNull);
      expect(CompanyCostCenter.normalizeCode('   '), isNull);
      expect(CompanyCostCenter.normalizeCode(' 1010 '), '1010');
    });

    test('insertMap omits an empty code instead of sending an empty string', () {
      final map = CompanyCostCenter.insertMap(
          companyId: 'c1', name: 'Obras', code: '  ');
      expect(map.containsKey('code'), isFalse);
      expect(map['kind'], 'department');
    });

    test('fromMap defaults kind and active for a partial row', () {
      final centre = CompanyCostCenter.fromMap({
        'id': 'x',
        'company_id': 'c1',
        'name': 'Projeto Norte',
        'kind': 'project',
      });
      expect(centre.kind, CostCenterKind.project);
      expect(centre.active, isTrue);
      expect(centre.monthlyBudget, isNull);
    });
  });

  group('ExpenseApproval', () {
    test('anything unknown is outside the flow', () {
      // Every pre-0041 row, and every entry in a flat company.
      expect(ExpenseApproval.fromName(null), ExpenseApproval.none);
      expect(ExpenseApproval.fromName('whatever'), ExpenseApproval.none);
      expect(ExpenseApproval.none.isInFlow, isFalse);
    });

    test('submittable states match company_expense_submit', () {
      // The RPC accepts none/draft/rejected as origin states.
      expect(ExpenseApproval.none.canSubmit, isTrue);
      expect(ExpenseApproval.draft.canSubmit, isTrue);
      expect(ExpenseApproval.rejected.canSubmit, isTrue);
      expect(ExpenseApproval.submitted.canSubmit, isFalse);
      expect(ExpenseApproval.approved.canSubmit, isFalse);
      expect(ExpenseApproval.paid.canSubmit, isFalse);
    });

    test('the author loses edit rights exactly when it leaves their hands', () {
      expect(ExpenseApproval.submitted.canAuthorEdit, isFalse);
      expect(ExpenseApproval.approved.canAuthorEdit, isFalse);
      expect(ExpenseApproval.rejected.canAuthorEdit, isTrue);
    });

    test('only submitted awaits a decision', () {
      expect(ExpenseApproval.submitted.awaitsDecision, isTrue);
      expect(ExpenseApproval.approved.awaitsDecision, isFalse);
    });
  });

  group('CompanyTx', () {
    CompanyTx parse(Map<String, dynamic> extra) => CompanyTx.fromMap({
          'id': 't1',
          'company_id': 'c1',
          'amount': 150.0,
          'occurred_on': '2026-07-27',
          ...extra,
        });

    test('reads the cost centre and the approval columns', () {
      final tx = parse({
        'cost_center_id': 'cc1',
        'approval_status': 'approved',
        'submitted_at': '2026-07-20T10:00:00Z',
        'approved_by': 'u2',
        'approved_at': '2026-07-21T09:30:00Z',
      });
      expect(tx.costCenterId, 'cc1');
      expect(tx.approval, ExpenseApproval.approved);
      expect(tx.submittedAt?.toUtc().day, 20);
      expect(tx.approvedBy, 'u2');
      expect(tx.approvedAt?.toUtc().hour, 9);
    });

    test('a row from before 0040/0041 parses with no allocation or flow', () {
      final tx = parse({});
      expect(tx.costCenterId, isNull);
      expect(tx.approval, ExpenseApproval.none);
      expect(tx.submittedAt, isNull);
      expect(tx.rejectionReason, isNull);
    });

    test('a malformed timestamp becomes null instead of throwing', () {
      expect(parse({'submitted_at': 'not-a-date'}).submittedAt, isNull);
      expect(parse({'approved_at': ''}).approvedAt, isNull);
    });

    test('insertMap never sends approval_status', () {
      // This is a security invariant, not a style choice: a client that could
      // set the column on insert could approve its own spending.
      final map = CompanyTx.insertMap(
        companyId: 'c1',
        createdBy: 'u1',
        amount: 10,
        description: 'Almoço',
        occurredOn: DateTime(2026, 7, 27),
        costCenterId: 'cc1',
      );
      expect(map.containsKey('approval_status'), isFalse);
      expect(map.containsKey('approved_by'), isFalse);
      expect(map['cost_center_id'], 'cc1');
    });

    test('insertMap omits the cost centre when there is none', () {
      final map = CompanyTx.insertMap(
        companyId: 'c1',
        createdBy: 'u1',
        amount: 10,
        description: '',
        occurredOn: DateTime(2026, 7, 27),
      );
      expect(map.containsKey('cost_center_id'), isFalse);
    });
  });

  group('CompanyMember', () {
    test('reads the reporting line, allocation and limit', () {
      final member = CompanyMember.fromMap({
        'company_id': 'c1',
        'user_id': 'u3',
        'role': 'gestor',
        'manager_id': 'u1',
        'cost_center_id': 'cc1',
        'approval_limit': 500,
      });
      expect(member.role, CompanyRole.gestor);
      expect(member.managerId, 'u1');
      expect(member.costCenterId, 'cc1');
      expect(member.approvalLimit, 500);
    });

    test('updateMap writes nulls so a limit or manager can be cleared', () {
      // Skipping null keys would make "remove this person's ceiling"
      // impossible — the old value would silently survive.
      final map = CompanyMember.updateMap(role: CompanyRole.member);
      expect(map['role'], 'member');
      expect(map.containsKey('manager_id'), isTrue);
      expect(map['manager_id'], isNull);
      expect(map.containsKey('approval_limit'), isTrue);
      expect(map['approval_limit'], isNull);
    });
  });

  group('CompanyMemberDetail', () {
    test('forwards the roster fields and tolerates a missing e-mail', () {
      // The identity RPC is optional (0032 adds it, 0033 drops it).
      const detail = CompanyMemberDetail(
        member: CompanyMember(
          companyId: 'c1',
          userId: 'u3',
          role: CompanyRole.financeiro,
          approvalLimit: 1000,
        ),
      );
      expect(detail.email, '');
      expect(detail.userId, 'u3');
      expect(detail.role, CompanyRole.financeiro);
      expect(detail.approvalLimit, 1000);
    });
  });
}
