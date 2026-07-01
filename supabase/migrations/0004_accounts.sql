-- SaldoCerto — migration 0004
-- Run in the Supabase SQL Editor after 0003.
-- Adds accounts/wallets (including credit cards) and links transactions to them.
create table
  if not exists public.accounts (
    id uuid primary key default gen_random_uuid (),
    user_id uuid not null references auth.users (id) on delete cascade,
    name text not null,
    type text not null default 'checking' check (
      type in ('checking', 'savings', 'cash', 'credit_card')
    ),
    color bigint not null default 4280192602, -- 0xFF1E8E5A
    icon text not null default 'wallet',
    credit_limit numeric(14, 2), -- credit cards only
    closing_day int, -- credit cards only (1..31)
    due_day int, -- credit cards only (1..31)
    created_at timestamptz not null default now ()
  );

create index if not exists accounts_user_idx on public.accounts (user_id);

alter table public.accounts enable row level security;

drop policy if exists "accounts are self-owned" on public.accounts;

create policy "accounts are self-owned" on public.accounts for all using (auth.uid () = user_id)
with
  check (auth.uid () = user_id);

-- Link a transaction to an account/card (nullable = unassigned).
alter table public.transactions
add column if not exists account_id uuid references public.accounts (id) on delete set null;
