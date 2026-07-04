-- SaldoCerto — migration 0011
-- Run in the Supabase SQL Editor after 0010.
-- Per-user tutorial progress, so "seen once" follows the account across devices
-- (and rides the offline mirror). Two columns on profiles:
--   * tutorials_seen  — ids of guided tours already shown.
--   * tutorials_armed — whether auto-tours are enabled for this user.

alter table public.profiles
  add column if not exists tutorials_seen  text[]  not null default '{}',
  add column if not exists tutorials_armed boolean not null default false;

-- Arm brand-new signups so they get the guided tours after onboarding. Existing
-- rows keep the default `false`, so tutorials never suddenly appear for users
-- who already had an account.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, tutorials_armed)
  values (new.id, new.raw_user_meta_data ->> 'full_name', true)
  on conflict (id) do nothing;
  return new;
end;
$$;
