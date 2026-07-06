-- SaldoCerto — migration 0014
-- Run in the Supabase SQL Editor after 0013.
--
-- Optional 50/30/20 budgeting method:
--   categories.bucket      — which bucket a category belongs to, or NULL
--                            (unclassified). One of needs / wants / savings.
--   profiles.budget_method — the active method: 'none' (default) or 'm503020'.
-- Defaults match the Dart fromMap fallbacks (Category.fromMap / Profile.fromMap).

alter table public.categories
  add column if not exists bucket text
  check (bucket is null or bucket in ('needs', 'wants', 'savings'));

alter table public.profiles
  add column if not exists budget_method text not null default 'none'
  check (budget_method in ('none', 'm503020'));
