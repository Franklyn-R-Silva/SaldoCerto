-- Competence date: the month a transaction counts toward for the balance and
-- the monthly budget. Applied manually in the Supabase SQL Editor, like the
-- previous migrations.
--
-- For most rows competence equals `occurred_on` (the purchase date). For a
-- credit-card purchase it is the FIRST DAY of the month the card's invoice
-- closes, so a purchase made after the card already closed counts on the *next*
-- invoice's month instead of the purchase month. The app fills this on write
-- (see `competenceFor` + `Tx.insertMap`); this migration backfills existing rows
-- to their `occurred_on` so nothing shifts retroactively.
alter table public.transactions
  add column if not exists competence_date date;

update public.transactions
  set competence_date = occurred_on
  where competence_date is null;

-- The monthly list/dashboard/budget now filter on this column, so index it the
-- same way `occurred_on` is used (per user, by date).
create index if not exists transactions_user_competence_idx
  on public.transactions (user_id, competence_date);
