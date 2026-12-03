-- SaldoCerto — remove SECURITY DEFINER functions from the public API (fix for 0018)
-- Run it in the Supabase SQL Editor. Idempotent, does not change data.
--
-- Why 0018 was not enough: when a function is created, Postgres grants EXECUTE to
-- the PUBLIC role automatically. `anon`/`authenticated` inherit through PUBLIC, so
-- `revoke ... from anon, authenticated` does not remove the access. It has to be
-- revoked from PUBLIC. (Database linter warnings 0028/0029.)

-- Trigger/maintenance functions: they must NEVER be callable via /rest/v1/rpc.
-- The trigger keeps working: triggers do not depend on a GRANT to the caller.
revoke execute on function public.handle_new_user()            from public;
revoke execute on function public.set_transaction_competence() from public;
do $$
begin
  if exists (select 1 from pg_proc where proname = 'rls_auto_enable'
             and pronamespace = 'public'::regnamespace) then
    execute 'revoke execute on function public.rls_auto_enable() from public';
  end if;
end $$;

-- delete_user IS called by the app (account deletion), but it must not be open
-- to the anon role or to PUBLIC. Revoke from PUBLIC and grant only to authenticated.
-- (The function checks auth.uid() internally; the remaining 0029 warning is intentional.)
revoke execute on function public.delete_user() from public;
grant  execute on function public.delete_user() to authenticated;
