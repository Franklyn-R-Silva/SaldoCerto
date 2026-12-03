-- SaldoCerto — migration 0034
-- Fix: creating a company failed with
--   "new row violates row-level security policy for table \"companies\"" (42501).
--
-- Cause: the app does `insert(...).select('id').single()`, i.e. INSERT ... RETURNING.
-- With RLS, Postgres applies the SELECT policy to the returned row. The policy was
-- only `is_company_member(id)`, which requires a row in company_members, but the
-- owner's membership is only created by the AFTER INSERT trigger `handle_new_company`,
-- which runs AFTER the RETURNING visibility check. Result: the freshly inserted
-- row did not pass the SELECT policy and the whole INSERT was rejected.
-- (Symptom: `public.companies` with 0 rows; it never worked for anyone.)
--
-- Fix: let the OWNER read their own company directly through owner_id (which is
-- already on the row), so RETURNING passes right away without depending on the trigger.
-- It is also semantically right: the owner should always see their own company.
-- Idempotent.

drop policy if exists "companies readable by members" on public.companies;
create policy "companies readable by members" on public.companies for select
  using (
    owner_id = (select auth.uid())
    or public.is_company_member (id)
  );
