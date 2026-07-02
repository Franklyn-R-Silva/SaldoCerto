-- SaldoCerto — account self-deletion (Google Play / LGPD compliance)
-- Run this in the Supabase SQL Editor after 0001..0004.
--
-- The app uses only the anon/publishable key, which cannot delete rows from
-- auth.users. This SECURITY DEFINER function runs with the owner's privileges
-- (postgres) and deletes ONLY the calling user (auth.uid()). Every user table
-- references auth.users (id) ON DELETE CASCADE (see 0001..0004), so removing
-- the auth row cascades to profiles, categories, transactions, recurring_bills,
-- savings_goals and accounts — no orphan data is left behind.

create or replace function public.delete_user()
returns void
language plpgsql
security definer set search_path = public, auth
as $$
begin
  -- auth.uid() is null when called without a valid JWT; guard against it so the
  -- function can never wipe an unintended row.
  if auth.uid() is null then
    raise exception 'not authenticated';
  end if;

  delete from auth.users where id = auth.uid();
end;
$$;

-- Only signed-in users may call it; never anon/public.
revoke all on function public.delete_user() from public, anon;
grant execute on function public.delete_user() to authenticated;
