-- SaldoCerto — migration 0008
-- Run in the Supabase SQL Editor after 0007.
-- Opt-in per-category budget rollover: when enabled, last month's leftover
-- (limit − spent) is added to this month's available budget for that category.

-- Per-category toggle. Off by default so existing categories are unchanged and
-- the feature is strictly opt-in (e.g. fixed-bill categories stay off).
alter table public.categories
add column if not exists rollover_enabled boolean not null default false;
