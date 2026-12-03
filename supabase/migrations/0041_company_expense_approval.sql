-- SaldoCerto — migration 0041
-- Expense approval flow. Run it in the SQL Editor after 0040.
--
-- WHY A NEW COLUMN, instead of reusing `status`:
--   `status` (settled|pending) answers "has the money gone out?" and feeds the
--   cash flow, the calendar and the income statement (DRE). Approval answers "may I spend?".
--   They are independent axes: an expense can be approved and not paid yet.
--   Overloading `status` would break the reports that already exist.
--
-- WHY RPCs, and not an UPDATE policy:
--   "only THIS employee's manager, and only up to their approval limit" does not fit
--   well in a `with check`. And leaving `approval_status` writable by the client means
--   anyone can approve themselves with a PATCH. Transitions only happen through
--   these functions, which are SECURITY DEFINER and check permissions inside.
--
-- Idempotent.

-- ---------------------------------------------------------------------------
-- 1) Approval columns
-- ---------------------------------------------------------------------------
-- Default 'none': every existing entry, and every entry of a company in
-- 'flat' mode, stays out of the flow. Nothing changes for whoever did not opt into the hierarchy.
alter table public.company_transactions
  add column if not exists approval_status text not null default 'none',
  add column if not exists submitted_at timestamptz,
  add column if not exists approved_by uuid references auth.users (id) on delete set null,
  add column if not exists approved_at timestamptz,
  add column if not exists rejection_reason text;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'company_transactions_approval_status_check'
  ) then
    alter table public.company_transactions
      add constraint company_transactions_approval_status_check check (
        approval_status in (
          'none', 'draft', 'submitted', 'approved', 'rejected', 'paid'
        )
      );
  end if;
end $$;

-- The approval queue is the hottest read on the manager's screen. Partial index:
-- the vast majority of rows are 'none' and do not matter here.
create index if not exists company_transactions_approval_idx
  on public.company_transactions (company_id, approval_status)
  where approval_status <> 'none';

-- ---------------------------------------------------------------------------
-- 2) Audit trail (append-only)
-- ---------------------------------------------------------------------------
create table
  if not exists public.company_expense_events (
    id uuid primary key default gen_random_uuid (),
    expense_id uuid not null references public.company_transactions (id) on delete cascade,
    company_id uuid not null references public.companies (id) on delete cascade,
    actor_id uuid references auth.users (id) on delete set null,
    action text not null check (
      action in ('submitted', 'approved', 'rejected', 'paid', 'reopened')
    ),
    note text,
    created_at timestamptz not null default now ()
  );

create index if not exists company_expense_events_expense_idx
  on public.company_expense_events (expense_id, created_at);

-- ---------------------------------------------------------------------------
-- 3) Who can approve ONE entry
-- ---------------------------------------------------------------------------
create or replace function public.can_approve_company_tx (p_tx uuid)
  returns boolean
  language plpgsql
  stable
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_author uuid;
  v_amount numeric;
  v_cc     uuid;
  v_role   text;
  v_limit  numeric;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.created_by, t.amount, t.cost_center_id
    into v_cid, v_author, v_amount, v_cc
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null then
    return false;
  end if;

  v_role := public.company_role_of (v_cid);
  if v_role is null then
    return false;
  end if;

  -- owner/admin approve anything, including their own entry: they are the
  -- top of the chain, and locking them out would be a dead end in a one-person
  -- company. Self-approval is recorded in company_expense_events.
  if v_role in ('owner', 'admin') then
    return true;
  end if;

  -- From the manager down, nobody approves their own expense.
  if v_author = v_me then
    return false;
  end if;

  -- Approval limit: above it, it goes up to owner/admin.
  select m.approval_limit into v_limit
  from public.company_members m
  where m.company_id = v_cid and m.user_id = v_me;

  if v_limit is not null and v_amount > v_limit then
    return false;
  end if;

  if v_role = 'financeiro' then
    return true;
  end if;

  if v_role = 'gestor' then
    return exists (
      -- people who report to me
      select 1 from public.company_members m
      where m.company_id = v_cid
        and m.user_id = v_author
        and m.manager_id = v_me
    ) or (
      -- or an expense allocated to my cost center
      v_cc is not null and exists (
        select 1 from public.company_members m
        where m.company_id = v_cid
          and m.user_id = v_me
          and m.cost_center_id = v_cc
      )
    );
  end if;

  return false;
end;
$$;

-- ---------------------------------------------------------------------------
-- 4) State transitions
-- ---------------------------------------------------------------------------
-- An employee submits their own expense for approval. 'rejected' goes back to the
-- queue (fixed and resubmitted), which is why it is among the source states.
create or replace function public.company_expense_submit (p_tx uuid)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_author uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.created_by, t.approval_status
    into v_cid, v_author, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if v_author is distinct from v_me then
    raise exception 'not_the_author' using errcode = 'insufficient_privilege';
  end if;

  if v_status not in ('none', 'draft', 'rejected') then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  update public.company_transactions
  set approval_status = 'submitted',
      submitted_at = now (),
      -- clear the previous rejection so the second round is not confusing
      rejection_reason = null
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action)
  values (p_tx, v_cid, v_me, 'submitted');
end;
$$;

create or replace function public.company_expense_approve (
  p_tx uuid,
  p_note text default null
)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.approval_status
    into v_cid, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if v_status <> 'submitted' then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  if not public.can_approve_company_tx (p_tx) then
    raise exception 'not_allowed_to_approve' using errcode = 'insufficient_privilege';
  end if;

  update public.company_transactions
  set approval_status = 'approved',
      approved_by = v_me,
      approved_at = now ()
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action, note)
  values (p_tx, v_cid, v_me, 'approved', p_note);
end;
$$;

-- Rejection REQUIRES a reason: without it the employee does not know what to fix.
create or replace function public.company_expense_reject (
  p_tx uuid,
  p_reason text
)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  if p_reason is null or btrim(p_reason) = '' then
    raise exception 'reason_required' using errcode = 'check_violation';
  end if;

  select t.company_id, t.approval_status
    into v_cid, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if v_status <> 'submitted' then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  if not public.can_approve_company_tx (p_tx) then
    raise exception 'not_allowed_to_approve' using errcode = 'insufficient_privilege';
  end if;

  update public.company_transactions
  set approval_status = 'rejected',
      rejection_reason = btrim(p_reason),
      approved_by = null,
      approved_at = null
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action, note)
  values (p_tx, v_cid, v_me, 'rejected', btrim(p_reason));
end;
$$;

-- Finance closes the cycle: marks it as paid AND settles it in the ledger (`status`),
-- which is what the DRE and the cash flow read. This is where the two axes meet.
create or replace function public.company_expense_mark_paid (p_tx uuid)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.approval_status
    into v_cid, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if not public.has_company_role (v_cid, array['owner', 'admin', 'financeiro']) then
    raise exception 'not_allowed_to_pay' using errcode = 'insufficient_privilege';
  end if;

  if v_status <> 'approved' then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  update public.company_transactions
  set approval_status = 'paid',
      status = 'settled'
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action)
  values (p_tx, v_cid, v_me, 'paid');
end;
$$;

-- ---------------------------------------------------------------------------
-- 5) The approver's queue
-- ---------------------------------------------------------------------------
-- `security invoker` on purpose: the company_transactions RLS still applies,
-- and the function only adds the "can I approve this" filter. It keeps the
-- approval limit rule in a single place instead of reimplementing it in the client.
create or replace function public.company_expenses_to_approve (p_cid uuid)
  returns setof public.company_transactions
  language sql
  stable
  security invoker
  set search_path = public
as $$
  select t.*
  from public.company_transactions t
  where t.company_id = p_cid
    and t.approval_status = 'submitted'
    and public.can_approve_company_tx (t.id)
  order by t.submitted_at asc;
$$;

-- ---------------------------------------------------------------------------
-- 6) RLS
-- ---------------------------------------------------------------------------
alter table public.company_expense_events enable row level security;

-- Read-only, and only for events of entries the user can already see: the
-- subquery runs under the company_transactions RLS, so the 0040 visibility rule
-- is inherited for free. NO insert/update/delete policy: the trail is only
-- written by the functions above, which are SECURITY DEFINER.
drop policy if exists "expense events readable" on public.company_expense_events;
create policy "expense events readable" on public.company_expense_events for select
  using (
    exists (
      select 1 from public.company_transactions t
      where t.id = expense_id
    )
  );

-- Locks editing of an entry that has entered the flow: once submitted,
-- only owner/admin/financeiro can change it. Without this an employee could enter R$ 50,
-- get it approved, and then change the amount to R$ 5,000.
drop policy if exists "company tx update" on public.company_transactions;
create policy "company tx update" on public.company_transactions for update
  using (
    public.can_see_company_tx (company_id, created_by, cost_center_id)
    and (
      public.company_access_mode (company_id) = 'flat'
      or public.company_role_of (company_id) in ('owner', 'admin', 'financeiro')
      or approval_status in ('none', 'draft', 'rejected')
    )
  )
  with check (public.is_company_member (company_id));
