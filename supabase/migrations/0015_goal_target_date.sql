-- SaldoCerto — migration 0015
-- Run in the Supabase SQL Editor after 0014.
--
-- Optional target date for a savings goal, so the app can suggest a monthly
-- deposit ("save R$ X/month to get there by <date>"). Nullable/additive; the
-- default (null) matches SavingsGoal.fromMap.

alter table public.savings_goals
  add column if not exists target_date date;
