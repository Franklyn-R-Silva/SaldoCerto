-- SaldoCerto — migration 0040
-- User hierarchy + cost centers. Run it in the SQL Editor after 0039.
--
-- Two new roles (`gestor` = manager, `financeiro` = finance) and the allocation
-- structure by department/project that the approval flow (0041) uses to know WHO
-- approves WHAT.
--
-- COMPATIBILITY — read before changing anything:
--   * The employee role is still stored as 'member'. Only the pt-BR label
--     is "Colaborador". Renaming the value would mean migrating data for no gain.
--   * `companies.access_mode` exists so nothing breaks for current users. In 'flat'
--     (the default, and what every existing company gets) visibility is the same
--     as today: every member reads and writes everything. The hierarchy only applies
--     once the company opts into 'hierarchy' in its settings. Without that
--     switch, this migration would hide entries from people who see them today.
--
-- Idempotent.

-- ---------------------------------------------------------------------------
-- 1) companies: access mode and required cost center
-- ---------------------------------------------------------------------------
alter table public.companies
  add column if not exists access_mode text not null default 'flat',
  add column if not exists require_cost_center boolean not null default false;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'companies_access_mode_check'
  ) then
    alter table public.companies
      add constraint companies_access_mode_check
      check (access_mode in ('flat', 'hierarchy'));
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- 2) Cost centers (department or project)
-- ---------------------------------------------------------------------------
-- Created BEFORE the columns that reference it.
create table
  if not exists public.company_cost_centers (
    id uuid primary key default gen_random_uuid (),
    company_id uuid not null references public.companies (id) on delete cascade,
    -- Optional hierarchy: "Sales > Sales SP". on delete set null so that
    -- deleting a parent does not take the children with it.
    parent_id uuid references public.company_cost_centers (id) on delete set null,
    name text not null,
    -- Accounting code, matches the accountant's chart of accounts.
    code text,
    kind text not null default 'department' check (
      kind in ('department', 'project')
    ),
    monthly_budget numeric(14, 2),
    active boolean not null default true,
    created_at timestamptz not null default now ()
  );

create index if not exists company_cost_centers_company_idx
  on public.company_cost_centers (company_id);

-- The code is unique WITHIN the company, but only when set; several centers
-- without a code must not collide with each other.
create unique index if not exists company_cost_centers_code_idx
  on public.company_cost_centers (company_id, code)
  where code is not null;

-- ---------------------------------------------------------------------------
-- 3) company_members: new roles, manager, home cost center and approval limit
-- ---------------------------------------------------------------------------
alter table public.company_members
  drop constraint if exists company_members_role_check;

alter table public.company_members
  add constraint company_members_role_check check (
    role in ('owner', 'admin', 'financeiro', 'gestor', 'member')
  );

alter table public.company_members
  -- Who approves this member's expenses. Null = falls back to owner/admin.
  add column if not exists manager_id uuid references auth.users (id) on delete set null,
  -- The member's default cost center (preselected on new entries and the
  -- manager's visibility scope).
  add column if not exists cost_center_id uuid references public.company_cost_centers (id) on delete set null,
  -- Approval limit: the maximum amount this member can approve. Null = no limit.
  add column if not exists approval_limit numeric(14, 2);

create index if not exists company_members_manager_idx
  on public.company_members (company_id, manager_id);

-- ---------------------------------------------------------------------------
-- 4) company_transactions: allocation
-- ---------------------------------------------------------------------------
alter table public.company_transactions
  add column if not exists cost_center_id uuid references public.company_cost_centers (id) on delete set null;

create index if not exists company_transactions_cost_center_idx
  on public.company_transactions (company_id, cost_center_id);

-- ---------------------------------------------------------------------------
-- 5) Helper functions (same pattern as 0030: SECURITY DEFINER + search_path)
-- ---------------------------------------------------------------------------
-- Reads the access mode without depending on the `companies` select policy (otherwise
-- the company_transactions policy would depend on the companies one, and each would
-- feed the other). Returns 'flat' for a missing id: the safe default is today's
-- permissive one, and the membership check happens earlier in the caller.
create or replace function public.company_access_mode (cid uuid)
  returns text
  language sql
  stable
  security definer
  set search_path = public
as $$
  select coalesce(
    (select c.access_mode from public.companies c where c.id = cid),
    'flat'
  );
$$;

-- The CURRENT user's role in the company (null if not a member).
create or replace function public.company_role_of (cid uuid)
  returns text
  language sql
  stable
  security definer
  set search_path = public
as $$
  select m.role
  from public.company_members m
  where m.company_id = cid and m.user_id = (select auth.uid());
$$;

-- Visibility rule for ONE entry. It is the heart of the hierarchy:
--   flat                      → every member sees everything (current behavior)
--   owner/admin/financeiro    → see everything
--   author                    → always sees what they entered
--   gestor                    → sees entries from their direct reports and from their cost center
--   member (employee)         → only what they entered themselves
create or replace function public.can_see_company_tx (
  cid uuid,
  tx_created_by uuid,
  tx_cost_center uuid
)
  returns boolean
  language sql
  stable
  security definer
  set search_path = public
as $$
  select case
    when not public.is_company_member (cid) then false
    when public.company_access_mode (cid) = 'flat' then true
    when public.company_role_of (cid) in ('owner', 'admin', 'financeiro') then true
    when tx_created_by = (select auth.uid()) then true
    when public.company_role_of (cid) = 'gestor' then (
      exists (
        select 1 from public.company_members m
        where m.company_id = cid
          and m.user_id = tx_created_by
          and m.manager_id = (select auth.uid())
      )
      or (
        tx_cost_center is not null
        and exists (
          select 1 from public.company_members m
          where m.company_id = cid
            and m.user_id = (select auth.uid())
            and m.cost_center_id = tx_cost_center
        )
      )
    )
    else false
  end;
$$;

-- ---------------------------------------------------------------------------
-- 6) Required cost center — enforced in the DATABASE, not in the UI
-- ---------------------------------------------------------------------------
-- Validating only in the form is not enough: PostgREST accepts a direct insert with the
-- anon key. The trigger decides.
create or replace function public.enforce_cost_center ()
  returns trigger
  language plpgsql
  security definer
  set search_path = public
as $$
begin
  -- On an UPDATE that does not touch the allocation, let it through. Without this,
  -- turning the requirement on would block ANY edit of an old entry without a cost
  -- center, including the 0041 approval RPCs, which only touch the status.
  if tg_op = 'UPDATE' and new.cost_center_id is not distinct from old.cost_center_id then
    return new;
  end if;

  if new.cost_center_id is null and exists (
    select 1 from public.companies c
    where c.id = new.company_id and c.require_cost_center
  ) then
    raise exception 'cost_center_required'
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

drop trigger if exists on_company_tx_cost_center on public.company_transactions;
create trigger on_company_tx_cost_center
  before insert or update on public.company_transactions
  for each row execute function public.enforce_cost_center ();

-- A trigger is not an RPC.
revoke execute on function public.enforce_cost_center () from anon, authenticated;

-- ---------------------------------------------------------------------------
-- 7) RLS
-- ---------------------------------------------------------------------------
alter table public.company_cost_centers enable row level security;

-- Every member READS the centers (needed to fill the entry's picker);
-- only owner/admin/financeiro create and maintain them.
drop policy if exists "cost centers readable by members" on public.company_cost_centers;
create policy "cost centers readable by members" on public.company_cost_centers for select
  using (public.is_company_member (company_id));

drop policy if exists "cost centers managed by admins" on public.company_cost_centers;
create policy "cost centers managed by admins" on public.company_cost_centers for all
  using (
    public.has_company_role (company_id, array['owner', 'admin', 'financeiro'])
  )
  with check (
    public.has_company_role (company_id, array['owner', 'admin', 'financeiro'])
  );

-- company_members: an UPDATE policy was missing since 0030; without it you cannot
-- assign a role, manager or approval limit. owner/admin manage it, with two locks:
-- nobody touches the owner's row, and nobody promotes themselves to 'owner'.
drop policy if exists "members updated by admins" on public.company_members;
create policy "members updated by admins" on public.company_members for update
  using (
    public.has_company_role (company_id, array['owner', 'admin'])
    and role <> 'owner'
  )
  with check (
    public.has_company_role (company_id, array['owner', 'admin'])
    and role <> 'owner'
  );

-- Same lock on removal: the owner cannot be removed from their own roster.
drop policy if exists "members removable by admins" on public.company_members;
create policy "members removable by admins" on public.company_members for delete
  using (
    public.has_company_role (company_id, array['owner', 'admin'])
    and role <> 'owner'
  );

-- company_transactions: the single "for all" policy from 0030 becomes four, because
-- reading and writing now have different rules.
drop policy if exists "company transactions by members" on public.company_transactions;

drop policy if exists "company tx select" on public.company_transactions;
create policy "company tx select" on public.company_transactions for select
  using (
    public.can_see_company_tx (company_id, created_by, cost_center_id)
  );

-- In 'hierarchy' the entry is created in the name of whoever enters it; in 'flat' it stays
-- as before (the client already fills created_by, but old rows may have null).
drop policy if exists "company tx insert" on public.company_transactions;
create policy "company tx insert" on public.company_transactions for insert
  with check (
    public.is_company_member (company_id)
    and (
      public.company_access_mode (company_id) = 'flat'
      or created_by = (select auth.uid())
    )
  );

drop policy if exists "company tx update" on public.company_transactions;
create policy "company tx update" on public.company_transactions for update
  using (
    public.can_see_company_tx (company_id, created_by, cost_center_id)
  )
  with check (public.is_company_member (company_id));

drop policy if exists "company tx delete" on public.company_transactions;
create policy "company tx delete" on public.company_transactions for delete
  using (
    public.is_company_member (company_id)
    and (
      public.company_access_mode (company_id) = 'flat'
      or public.company_role_of (company_id) in ('owner', 'admin', 'financeiro')
      or created_by = (select auth.uid())
    )
  );
