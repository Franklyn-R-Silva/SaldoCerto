-- SaldoCerto — transaction source (groundwork for automatic ingestion)
-- Run it in the Supabase SQL Editor. Idempotent.
--
-- Why: today every transaction is typed by hand. To keep the door open to
-- automatic ingestion (OFX/CSV import, reading notifications and, in the future,
-- Open Finance through an aggregator) without schema rework, each row now
-- records:
--   * source       — where it came from (default 'manual'; old rows become 'manual').
--   * external_id  — the transaction id at the provider (or a hash of the receipt/OFX),
--                    used for DEDUP: re-importing/re-syncing does not duplicate.
--   * synced_at    — when it was pulled/synced from the provider (null for manual).
--
-- No integration is turned on here: this only keeps the door open. Everything stays
-- protected by the existing policy (auth.uid() = user_id); no new RLS.

alter table public.transactions
  add column if not exists source text not null default 'manual'
    check (source in ('manual', 'import', 'notification', 'open_finance'));

alter table public.transactions
  add column if not exists external_id text;

alter table public.transactions
  add column if not exists synced_at timestamptz;

-- Dedup only for rows from an external source: a provider transaction (same
-- user + source + external_id) cannot come in twice. Manual rows have a
-- null external_id and stay out of the index (nulls do not collide), so there is
-- no restriction for whoever types by hand.
create unique index if not exists transactions_source_external_idx
  on public.transactions (user_id, source, external_id)
  where external_id is not null;
