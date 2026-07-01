-- SaldoCerto — migration 0003
-- Run in the Supabase SQL Editor after 0002.
-- Lets a recurring bill be either permanent or period-bound (N months).

alter table public.recurring_bills
  -- First month the bill applies (first day of the month). Null = permanent.
  add column if not exists start_month date,
  -- Number of months the bill stays active. Null = permanent (no end).
  add column if not exists total_months int;
