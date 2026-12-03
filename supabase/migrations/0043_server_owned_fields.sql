-- SaldoCerto — migration 0043
-- Run in the Supabase SQL Editor after 0042.
--
-- Closes three direct writes through the REST API that the policies let through.
-- They all use the publishable key that ships inside the app, so any signed-in
-- user could do this with a PATCH/POST:
--
--   1) profiles.plan: `update profiles set plan = 'pro'` on your own profile
--      unlocked Premium and Company mode for free. Pix purchases are granted by hand
--      in the SQL Editor; the "profiles are self-owned" policy (0018) let the row
--      owner write any column, this one included.
--   2) company_transactions: in 'hierarchy' mode an employee could write
--      `approval_status = 'approved'` straight onto their own entry (on INSERT or
--      on an UPDATE while 'none'/'draft'/'rejected'). 0041 says only the RPCs
--      touch this field, but the policy's `with check` only checks membership.
--   3) company_members: the 0030 INSERT policy let an admin add
--      any user_id with any role, including 'owner', and nobody can edit or remove
--      an 'owner' row afterwards (0040). Joining a company only
--      happens through `handle_new_company` and `redeem_company_invite`, which are
--      SECURITY DEFINER; the app never inserts into this table.
--
-- How the triggers decide who may write: `current_user` is the request's role.
-- From the app (PostgREST) it is 'authenticated' or 'anon'. The SQL Editor runs as
-- postgres, SECURITY DEFINER functions run as their owner (postgres) and the
-- verify-purchase edge function uses service_role; those stay free. That is
-- why the functions below are SECURITY INVOKER (the default): as definer,
-- `current_user` would always be the owner and the lock would lock nobody.
--
-- The triggers do not raise errors: the value sent by the client is replaced by the old
-- value (or by the default, on INSERT). That way a legitimate write that resends the
-- whole row (offline queue) does not break, and the fraud attempt changes nothing.
--
-- Idempotent.

-- ---------------------------------------------------------------------------
-- 1) profiles.plan only changes on the server
-- ---------------------------------------------------------------------------
create or replace function public.guard_profile_plan()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_user in ('authenticated', 'anon') then
    if tg_op = 'INSERT' then
      new.plan := 'free';
    else
      new.plan := old.plan;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists guard_profile_plan on public.profiles;
create trigger guard_profile_plan
  before insert or update on public.profiles
  for each row execute function public.guard_profile_plan();

-- ---------------------------------------------------------------------------
-- 2) Approval fields only change through the 0041 RPCs
-- ---------------------------------------------------------------------------
create or replace function public.guard_company_tx_approval()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_user in ('authenticated', 'anon') then
    if tg_op = 'INSERT' then
      new.approval_status := 'none';
      new.submitted_at := null;
      new.approved_by := null;
      new.approved_at := null;
      new.rejection_reason := null;
    else
      new.approval_status := old.approval_status;
      new.submitted_at := old.submitted_at;
      new.approved_by := old.approved_by;
      new.approved_at := old.approved_at;
      new.rejection_reason := old.rejection_reason;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists guard_company_tx_approval on public.company_transactions;
create trigger guard_company_tx_approval
  before insert or update on public.company_transactions
  for each row execute function public.guard_company_tx_approval();

-- ---------------------------------------------------------------------------
-- 3) Nobody inserts a member directly through the API
-- ---------------------------------------------------------------------------
drop policy if exists "members managed by admins" on public.company_members;
