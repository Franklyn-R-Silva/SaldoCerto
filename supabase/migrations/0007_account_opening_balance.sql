-- SaldoCerto — migration 0007
-- Run in the Supabase SQL Editor after 0006.
-- Gives accounts a real, all-time balance: an opening balance plus every
-- income/expense (transfers included, since each leg is an income/expense row).

-- 1) Opening/initial balance per account (wallets). Cards keep 0 — their figure
--    is the invoice, not a running balance.
alter table public.accounts
add column if not exists opening_balance numeric(14, 2) not null default 0;

-- 2) A view exposing each account's current balance. `security_invoker` makes
--    the view run with the caller's privileges, so the existing RLS on
--    `accounts` and `transactions` still restricts every row to its owner.
create or replace view public.account_balances
with
  (security_invoker = true) as
select
  a.id as account_id,
  a.user_id,
  a.opening_balance + coalesce(
    sum(t.amount) filter (
      where
        t.type = 'income'
    ),
    0
  ) - coalesce(
    sum(t.amount) filter (
      where
        t.type = 'expense'
    ),
    0
  ) as balance
from
  public.accounts a
  left join public.transactions t on t.account_id = a.id
group by
  a.id,
  a.user_id,
  a.opening_balance;
