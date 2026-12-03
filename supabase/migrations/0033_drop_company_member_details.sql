-- SaldoCerto — migration 0033
-- Reverts 0032: drops the company_members_detailed function (member e-mail
-- lookup). Run it in the SQL Editor after 0032 if you already applied it and want
-- to undo it. Forward-only: 0032 creates, 0033 drops. Idempotent.
--
-- NOTE: with this function gone, the app can no longer show the e-mail in the
-- member roster; the roster goes back to showing only the role (and "you"). If you
-- keep the roster-by-e-mail PR, close it or change it so it does not depend
-- on this RPC.

drop function if exists public.company_members_detailed (uuid);
