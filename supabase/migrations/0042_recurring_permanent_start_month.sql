-- SaldoCerto — migration 0042
-- Run in the Supabase SQL Editor after 0041.
--
-- PERMANENT recurring bills now have a start month.
--
-- Until now `start_month` was only filled for bills with a period; permanent ones
-- had null and `isActiveInMonth` treated them as active in ANY month. In
-- practice the bill was charged in months before it was even created:
-- going to January showed the rent registered in July. It also
-- skewed the 6-month chart, the average that sizes the emergency
-- fund and the rollover calculation (inflating the previous month's spending and
-- cancelling out a category's legitimate leftover).
--
-- The backfill uses the month of `created_at`, the best available approximation of
-- "since when does this bill exist". The user can fix any row through the
-- new "Vigente desde" (active since) field in the form (useful for an old bill that
-- was only registered now).
--
-- Idempotent: only touches rows that do not have `start_month` yet.

update public.recurring_bills
set start_month = date_trunc('month', created_at)::date
where start_month is null;
