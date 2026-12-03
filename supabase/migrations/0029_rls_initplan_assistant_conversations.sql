-- SaldoCerto — migration 0029: RLS performance for assistant_conversations
-- Run it in the Supabase SQL Editor. Idempotent, changes neither data nor semantics.
--
-- The performance advisor (0003 auth_rls_initplan) flags that the policy calls
-- `auth.uid()` once PER ROW. Wrapping it in a subquery `(select auth.uid())` makes
-- Postgres evaluate the function ONCE per query (initplan), not per row: same
-- access rule, better plan at scale. See:
-- https://supabase.com/docs/guides/database/postgres/row-level-security#call-functions-with-select

drop policy if exists "assistant conversations are self-owned"
  on public.assistant_conversations;
create policy "assistant conversations are self-owned"
  on public.assistant_conversations for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
