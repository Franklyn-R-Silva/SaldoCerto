-- Harden transactions.competence_date so it can never be NULL. Applied manually
-- in the Supabase SQL Editor, like the previous migrations.
--
-- Why: the app filters a month by `competence_date`, so a row with NULL
-- competence disappears from the dashboard/list. Migration 0016 backfilled
-- existing rows and the current app always writes the column, BUT an OLDER app
-- build still in the wild inserts transactions WITHOUT competence_date — those
-- would land as NULL and silently vanish. A plain DEFAULT can't reference another
-- column, so a BEFORE trigger fills it from occurred_on when missing. Safe for
-- every client: old builds get competence = occurred_on (correct for non-card
-- purchases); new builds keep the invoice-month value they send.

-- Backfill any stragglers (idempotent; 0 rows once 0016 has run).
update public.transactions
  set competence_date = occurred_on
  where competence_date is null;

create or replace function public.set_transaction_competence()
returns trigger
language plpgsql
as $$
begin
  if new.competence_date is null then
    new.competence_date := new.occurred_on;
  end if;
  return new;
end;
$$;

drop trigger if exists trg_set_transaction_competence on public.transactions;
create trigger trg_set_transaction_competence
  before insert or update on public.transactions
  for each row execute function public.set_transaction_competence();
