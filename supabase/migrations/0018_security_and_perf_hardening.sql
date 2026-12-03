-- SaldoCerto — database security and performance hardening
-- Fixes ALL Supabase Database Linter warnings (security + performance).
-- Run it in the Supabase SQL Editor. It is idempotent and does not change data.
--
-- Where the warnings come from (get_advisors):
--   SECURITY
--     0011 function_search_path_mutable  → set_transaction_competence
--     0028/0029 SECURITY DEFINER exposed → handle_new_user, delete_user,
--               rls_auto_enable executable via /rest/v1/rpc by anon/authenticated
--   PERFORMANCE
--     0001 unindexed_foreign_keys → transactions.category_id, transactions.account_id,
--               recurring_bills.category_id
--     0003 auth_rls_initplan → every policy uses auth.uid() re-evaluated per row;
--               switching to (select auth.uid()) evaluates it once per query
--     0005 unused_index → indexes never used (kept: the app uses tags/transfers,
--               there just has been no traffic yet; we do NOT drop them here)

-- ---------------------------------------------------------------------------
-- 1) SECURITY — pin the search_path of the trigger function (0011)
-- ---------------------------------------------------------------------------
-- Reasserts the immutable search_path. (handle_new_user and delete_user already set it.)
alter function public.set_transaction_competence() set search_path = public;

-- ---------------------------------------------------------------------------
-- 2) SECURITY — take SECURITY DEFINER functions out of the public API (0028/0029)
-- ---------------------------------------------------------------------------
-- These are trigger/maintenance functions: they must NOT be callable via PostgREST.
-- Revoking EXECUTE from anon/authenticated removes them from the /rest/v1/rpc endpoint.
-- (The trigger keeps running: triggers do not depend on a GRANT to the caller.)
revoke execute on function public.handle_new_user()           from anon, authenticated;
revoke execute on function public.set_transaction_competence() from anon, authenticated;
do $$
begin
  if exists (select 1 from pg_proc where proname = 'rls_auto_enable'
             and pronamespace = 'public'::regnamespace) then
    execute 'revoke execute on function public.rls_auto_enable() from anon, authenticated';
  end if;
end $$;
-- delete_user IS called by the app (account deletion). It stays executable only
-- for the signed-in user; the function itself checks auth.uid() internally.
-- (No revoke here; we only make sure anon cannot reach it.)
revoke execute on function public.delete_user() from anon;

-- ---------------------------------------------------------------------------
-- 3) PERFORMANCE — missing foreign key indexes (0001)
-- ---------------------------------------------------------------------------
create index if not exists transactions_category_id_idx
  on public.transactions (category_id);
create index if not exists transactions_account_id_idx
  on public.transactions (account_id);
create index if not exists recurring_bills_category_id_idx
  on public.recurring_bills (category_id);

-- ---------------------------------------------------------------------------
-- 4) PERFORMANCE — RLS initplan: wrap auth.uid() in a subquery (0003)
-- ---------------------------------------------------------------------------
-- (select auth.uid()) is evaluated once per query instead of once per row.
-- Recreates each self-owned policy keeping the exact semantics.

drop policy if exists "profiles are self-owned" on public.profiles;
create policy "profiles are self-owned" on public.profiles for all
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

drop policy if exists "categories are self-owned" on public.categories;
create policy "categories are self-owned" on public.categories for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "transactions are self-owned" on public.transactions;
create policy "transactions are self-owned" on public.transactions for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "recurring bills are self-owned" on public.recurring_bills;
create policy "recurring bills are self-owned" on public.recurring_bills for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "savings goals are self-owned" on public.savings_goals;
create policy "savings goals are self-owned" on public.savings_goals for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "accounts are self-owned" on public.accounts;
create policy "accounts are self-owned" on public.accounts for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Remaining warning (cannot be fixed with SQL):
--   auth_leaked_password_protection → turn it on in Authentication → Providers → Email
--   ("Prevent use of leaked passwords", HaveIBeenPwned check).
