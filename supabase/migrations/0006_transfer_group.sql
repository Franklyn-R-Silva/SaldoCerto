-- SaldoCerto — link the two legs of a transfer / bill payment.
-- Run this in the Supabase SQL Editor after 0001..0005.
--
-- A transfer is stored as two rows: an expense on the source account and an
-- income on the destination. Before this migration the legs were unlinked, so
-- deleting one left a half-transfer. `transfer_group` ties them together so the
-- app can delete/treat them as a pair.

alter table public.transactions
  add column if not exists transfer_group uuid;

create index if not exists transactions_transfer_group_idx
  on public.transactions (transfer_group);
