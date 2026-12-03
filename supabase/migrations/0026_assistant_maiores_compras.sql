-- SaldoCerto — assistant RPC: largest individual PURCHASES (with description).
-- Run it in the Supabase SQL Editor. Idempotent. Complements 0023/0024.
--
-- Unlike assistant_top_gastos (which groups by CATEGORY), this one returns the most
-- expensive individual TRANSACTIONS, to answer "what was the most expensive purchase?"
-- with the purchase NAME. Same MSLR pattern: `security invoker` + pinned search_path
-- → runs under the caller's RLS (auth.uid() = user_id). Excludes transfers.

create or replace function public.assistant_maiores_compras(
  p_start date,
  p_end date,
  p_limit int default 5
)
returns table (description text, amount numeric, category_id uuid, occurred_on date)
language sql
stable
security invoker
set search_path = public
as $$
  select t.description, t.amount, t.category_id, t.occurred_on
  from public.transactions t
  where t.type = 'expense'
    and t.transfer_group is null
    and coalesce(t.competence_date, t.occurred_on) >= p_start
    and coalesce(t.competence_date, t.occurred_on) <  p_end
  order by t.amount desc
  limit p_limit;
$$;
