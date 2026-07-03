/// The Supabase tables mirrored offline, in a safe replay/pull order.
///
/// Only real tables are listed — server-computed *views* (e.g.
/// `account_balances`) are never mirrored or pushed; those values are
/// recomputed in Dart from the mirrored base tables when offline.
class OfflineEntity {
  const OfflineEntity(this.table, {this.userColumn = 'user_id'});

  /// Supabase table name, also used as the local `records.entity` key.
  final String table;

  /// The column that equals the current user's id for RLS scoping. Every table
  /// scopes by `user_id` except `profiles`, whose PK `id` *is* the user id.
  final String userColumn;
}

const kOfflineEntities = <OfflineEntity>[
  OfflineEntity('profiles', userColumn: 'id'),
  OfflineEntity('categories'),
  OfflineEntity('accounts'),
  OfflineEntity('transactions'),
  OfflineEntity('recurring_bills'),
  OfflineEntity('savings_goals'),
];

// Convenient table-name constants so repositories and the sync engine agree on
// the exact `records.entity` string.
const kEntityProfiles = 'profiles';
const kEntityCategories = 'categories';
const kEntityAccounts = 'accounts';
const kEntityTransactions = 'transactions';
const kEntityRecurringBills = 'recurring_bills';
const kEntitySavingsGoals = 'savings_goals';
