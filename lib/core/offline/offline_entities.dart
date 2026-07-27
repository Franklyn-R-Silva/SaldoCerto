/// The Supabase tables mirrored offline, in a safe replay/pull order.
///
/// Only real tables are listed — server-computed *views* (e.g.
/// `account_balances`) are never mirrored or pushed; those values are
/// recomputed in Dart from the mirrored base tables when offline.
class OfflineEntity {
  const OfflineEntity(this.table,
      {this.userColumn = 'user_id', this.companyScoped = false});

  /// Supabase table name, also used as the local `records.entity` key.
  final String table;

  /// The column that equals the current user's id for RLS scoping. Every
  /// user-owned table scopes by `user_id` except `profiles`, whose PK `id` *is*
  /// the user id. Ignored when [companyScoped].
  final String userColumn;

  /// A company-shared table (no `user_id` column): visible to every member and
  /// scoped server-side by RLS (`is_company_member`). The pull selects all
  /// RLS-visible rows — every company the user belongs to — instead of filtering
  /// by [userColumn]. The local mirror still stores them under the signed-in
  /// user's id, so a different account on the same device never sees them (and
  /// sign-out wipes them); reads then filter by `company_id`, keeping company
  /// A's data out of company B.
  final bool companyScoped;
}

const kOfflineEntities = <OfflineEntity>[
  OfflineEntity('profiles', userColumn: 'id'),
  OfflineEntity('categories'),
  OfflineEntity('accounts'),
  OfflineEntity('transactions'),
  OfflineEntity('recurring_bills'),
  OfflineEntity('savings_goals'),
  OfflineEntity('companies', companyScoped: true),
  OfflineEntity('company_categories', companyScoped: true),
  // Before company_transactions on purpose: this list is the replay order, and
  // an entry can reference a cost centre that was created in the same offline
  // session.
  OfflineEntity('company_cost_centers', companyScoped: true),
  OfflineEntity('company_transactions', companyScoped: true),
];

// Convenient table-name constants so repositories and the sync engine agree on
// the exact `records.entity` string.
const kEntityProfiles = 'profiles';
const kEntityCategories = 'categories';
const kEntityAccounts = 'accounts';
const kEntityTransactions = 'transactions';
const kEntityRecurringBills = 'recurring_bills';
const kEntitySavingsGoals = 'savings_goals';
const kEntityCompanies = 'companies';
const kEntityCompanyCategories = 'company_categories';
const kEntityCompanyCostCenters = 'company_cost_centers';
const kEntityCompanyTransactions = 'company_transactions';
