-- SaldoCerto — migration 0012
-- Run in the Supabase SQL Editor after 0011.
--
-- Hardens account self-deletion. The FKs already cascade from auth.users, so
-- deleting the auth row is enough in theory — but if this function was never
-- applied (0005), or the delete of auth.users is blocked, the user's data would
-- survive. This version deletes the caller's rows from every public table
-- EXPLICITLY first (guaranteed erasure for LGPD/Play compliance), then removes
-- the auth.users row (which also cascades, harmlessly, over the now-empty rows).
--
-- SECURITY DEFINER runs with the function owner's privileges. Recreate it in the
-- SQL Editor so it is owned by `postgres`, which can delete from auth.users.

create or replace function public.delete_user()
returns void
language plpgsql
security definer
set search_path = public, auth
as $$
declare
  uid uuid := auth.uid();
begin
  -- Never run without a valid JWT, so it can't wipe an unintended row.
  if uid is null then
    raise exception 'not authenticated';
  end if;

  -- Explicitly erase the caller's data (belt-and-suspenders vs. the cascade).
  delete from public.transactions    where user_id = uid;
  delete from public.recurring_bills where user_id = uid;
  delete from public.savings_goals   where user_id = uid;
  delete from public.accounts        where user_id = uid;
  delete from public.categories      where user_id = uid;
  delete from public.profiles        where id = uid;

  -- Remove the auth user itself (revokes access; a re-login creates a new,
  -- empty user). Best-effort: if the owner role lacks DELETE on auth.users, the
  -- data above is already erased — don't fail the whole call over the auth row.
  begin
    delete from auth.users where id = uid;
  exception
    when insufficient_privilege then
      raise notice 'delete_user: no privilege to delete auth.users; data erased.';
  end;
end;
$$;

revoke all on function public.delete_user() from public, anon;
grant execute on function public.delete_user() to authenticated;
