-- SaldoCerto — migration 0002
-- Run in the Supabase SQL Editor after 0001.
-- Adds installment tracking to transactions and a savings_goals table.

-- ---------------------------------------------------------------------------
-- transactions: installment (parcelamento) metadata.
-- A purchase paid in N months becomes N rows sharing installment_group, each
-- with installment_number (1..N) and installment_total (N).
-- ---------------------------------------------------------------------------
alter table public.transactions
  add column if not exists installment_group uuid,
  add column if not exists installment_number int,
  add column if not exists installment_total int;

-- ---------------------------------------------------------------------------
-- savings_goals: put aside part of the salary toward a goal.
-- ---------------------------------------------------------------------------
create table if not exists public.savings_goals (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users (id) on delete cascade,
  name          text not null,
  target_amount numeric(14, 2) not null check (target_amount >= 0),
  saved_amount  numeric(14, 2) not null default 0 check (saved_amount >= 0),
  created_at    timestamptz not null default now()
);

create index if not exists savings_goals_user_idx
  on public.savings_goals (user_id);
alter table public.savings_goals enable row level security;

drop policy if exists "savings goals are self-owned" on public.savings_goals;
create policy "savings goals are self-owned"
  on public.savings_goals for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
