-- SaldoCerto — migration 0037
-- Soft delete (archive) of companies. Run it in the Supabase SQL Editor after 0036.
--
-- Archive instead of delete: safer than an irreversible cascading DELETE.
-- An archived company disappears from the lists of ALL members (the SELECT policy
-- of `companies` now requires `deleted_at is null`), but the rows stay in the
-- database for possible recovery/audit. Only the OWNER archives, through the
-- `archive_company` RPC (SECURITY DEFINER). Idempotent.

-- ---------------------------------------------------------------------------
-- 1) Archive column + index for active companies
-- ---------------------------------------------------------------------------
alter table public.companies
  add column if not exists deleted_at timestamptz;

create index if not exists companies_active_idx
  on public.companies (owner_id)
  where deleted_at is null;

-- ---------------------------------------------------------------------------
-- 2) Reading companies hides the archived ones
-- ---------------------------------------------------------------------------
-- Replaces the 0030 policy: it still requires membership, and now also that
-- the company is not archived. That way it disappears for every member.
drop policy if exists "companies readable by members" on public.companies;
create policy "companies readable by members" on public.companies for select
  using (public.is_company_member (id) and deleted_at is null);

-- ---------------------------------------------------------------------------
-- 3) RPC: only the owner archives the company
-- ---------------------------------------------------------------------------
-- SECURITY DEFINER to write `deleted_at`, explicitly checking that the caller
-- is the owner (the 0030 UPDATE policy also limits it to the owner, but the RPC
-- keeps the rule in a single place the app can call).
create or replace function public.archive_company (cid uuid)
  returns void
  language plpgsql
  security definer
  set search_path = public
as $$
begin
  if not exists (
    select 1 from public.companies c
    where c.id = cid and c.owner_id = (select auth.uid())
  ) then
    raise exception 'only the owner can archive the company';
  end if;
  update public.companies set deleted_at = now () where id = cid;
end;
$$;

revoke execute on function public.archive_company (uuid) from anon;
grant execute on function public.archive_company (uuid) to authenticated;
