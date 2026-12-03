-- SaldoCerto — purchase anti-fraud: purchaseToken → account link
-- Run it in the Supabase SQL Editor. Idempotent.
--
-- Why: the `verify-purchase` Edge Function validates the purchase with Google Play,
-- but on its own it does not stop the SAME purchaseToken from being resent by
-- different accounts (buy once, unlock Pro on many). This table records which
-- account redeemed each token; the function rejects it if the token already
-- belongs to another account.
--
-- Only the service_role (inside the Edge Function) reads/writes here. RLS enabled
-- WITHOUT policies = deny everything to anon/authenticated; service_role bypasses RLS.

create table if not exists public.verified_purchases (
  purchase_token text primary key,
  user_id        uuid not null references auth.users (id) on delete cascade,
  product_id     text not null,
  order_id       text,
  verified_at    timestamptz not null default now()
);

create index if not exists verified_purchases_user_idx
  on public.verified_purchases (user_id);

alter table public.verified_purchases enable row level security;
-- No policy: clients (anon/authenticated) have no access; only the
-- service_role, which bypasses RLS, touches this table.
