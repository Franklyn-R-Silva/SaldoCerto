-- SaldoCerto — extra assistant RPCs: compare months + list transactions
-- Run it in the Supabase SQL Editor. Idempotent. Complements 0023.
--
-- Same MSLR pattern: `security invoker` + pinned search_path → they run under the
-- caller's RLS (auth.uid() = user_id). The AI only classifies the intent; these
-- functions do the exact math.

-- COMPARA_MESES: expenses of month A vs month B (competence month) and the difference.
create or replace function public.assistant_compara(
  p_month_a date,
  p_month_b date
)
returns table (despesas_a numeric, despesas_b numeric, diferenca numeric)
language sql
stable
security invoker
set search_path = public
as $$
  with a as (
    select coalesce(sum(t.amount), 0) as v
    from public.transactions t
    where t.type = 'expense'
      and coalesce(t.competence_date, t.occurred_on) >= date_trunc('month', p_month_a)::date
      and coalesce(t.competence_date, t.occurred_on) <  (date_trunc('month', p_month_a) + interval '1 month')::date
  ),
  b as (
    select coalesce(sum(t.amount), 0) as v
    from public.transactions t
    where t.type = 'expense'
      and coalesce(t.competence_date, t.occurred_on) >= date_trunc('month', p_month_b)::date
      and coalesce(t.competence_date, t.occurred_on) <  (date_trunc('month', p_month_b) + interval '1 month')::date
  )
  select a.v, b.v, a.v - b.v from a, b;
$$;

-- LISTA_TRANSACOES: expenses in one category over the period, newest first.
create or replace function public.assistant_lista_categoria(
  p_category_id uuid,
  p_start date,
  p_end date,
  p_limit int default 10
)
returns table (description text, amount numeric, occurred_on date)
language sql
stable
security invoker
set search_path = public
as $$
  select t.description, t.amount, t.occurred_on
  from public.transactions t
  where t.type = 'expense'
    and t.category_id = p_category_id
    and coalesce(t.competence_date, t.occurred_on) >= p_start
    and coalesce(t.competence_date, t.occurred_on) <  p_end
  order by t.occurred_on desc
  limit p_limit;
$$;
