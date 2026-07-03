-- SaldoCerto — migration 0010
-- Run in the Supabase SQL Editor after 0009.
-- Lets a recurring entry be either an expense (outflow) or a recurring income
-- (inflow, e.g. salary, rent received). Mirrors the `type` convention already
-- used on `transactions`. Default 'expense' keeps every existing row an expense
-- with zero data migration.

alter table public.recurring_bills
  add column if not exists type text not null default 'expense'
    check (type in ('expense', 'income'));
