-- SaldoCerto — initial schema
-- Run this in the Supabase SQL Editor (Dashboard → SQL Editor → New query).
-- Every table is scoped per user via Row Level Security using auth.uid().

-- ---------------------------------------------------------------------------
-- profiles: one row per auth user; created automatically on signup (trigger).
-- ---------------------------------------------------------------------------
create table if not exists public.profiles (
  id             uuid primary key references auth.users (id) on delete cascade,
  full_name      text,
  monthly_salary numeric(14, 2) not null default 0,
  currency       text not null default 'BRL',
  created_at     timestamptz not null default now(),
  updated_at     timestamptz not null default now()
);

alter table public.profiles enable row level security;

drop policy if exists "profiles are self-owned" on public.profiles;
create policy "profiles are self-owned"
  on public.profiles for all
  using (auth.uid() = id)
  with check (auth.uid() = id);

-- Auto-create a profile row when a new auth user signs up.
create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name)
  values (new.id, new.raw_user_meta_data ->> 'full_name')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- ---------------------------------------------------------------------------
-- categories: user-defined budget buckets with a monthly limit.
-- ---------------------------------------------------------------------------
create table if not exists public.categories (
  id            uuid primary key default gen_random_uuid(),
  user_id       uuid not null references auth.users (id) on delete cascade,
  name          text not null,
  color         bigint not null default 4280192602, -- 0xFF1E8E5A
  icon          text not null default 'category',
  monthly_limit numeric(14, 2) not null default 0,
  created_at    timestamptz not null default now()
);

create index if not exists categories_user_idx on public.categories (user_id);
alter table public.categories enable row level security;

drop policy if exists "categories are self-owned" on public.categories;
create policy "categories are self-owned"
  on public.categories for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- transactions: individual expenses / income.
-- ---------------------------------------------------------------------------
create table if not exists public.transactions (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  category_id uuid references public.categories (id) on delete set null,
  amount      numeric(14, 2) not null check (amount >= 0),
  description text not null default '',
  occurred_on date not null default current_date,
  type        text not null default 'expense' check (type in ('expense', 'income')),
  created_at  timestamptz not null default now()
);

create index if not exists transactions_user_month_idx
  on public.transactions (user_id, occurred_on);
alter table public.transactions enable row level security;

drop policy if exists "transactions are self-owned" on public.transactions;
create policy "transactions are self-owned"
  on public.transactions for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);

-- ---------------------------------------------------------------------------
-- recurring_bills: fixed monthly bills.
-- ---------------------------------------------------------------------------
create table if not exists public.recurring_bills (
  id          uuid primary key default gen_random_uuid(),
  user_id     uuid not null references auth.users (id) on delete cascade,
  category_id uuid references public.categories (id) on delete set null,
  name        text not null,
  amount      numeric(14, 2) not null check (amount >= 0),
  due_day     int not null default 1 check (due_day between 1 and 31),
  active      boolean not null default true,
  created_at  timestamptz not null default now()
);

create index if not exists recurring_user_idx on public.recurring_bills (user_id);
alter table public.recurring_bills enable row level security;

drop policy if exists "recurring bills are self-owned" on public.recurring_bills;
create policy "recurring bills are self-owned"
  on public.recurring_bills for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
