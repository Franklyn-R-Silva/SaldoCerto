-- SaldoCerto — migration 0038
-- Calculation RPCs for the "Company assistant". Run it in the SQL Editor after 0037.
--
-- Same MSLR pattern as the personal assistant (0023): the `ask-company` Edge Function
-- only classifies the intent; THESE functions do all the math
-- deterministically. They are `security invoker` + pinned `search_path` → they run under
-- the COMPANY RLS (is_company_member(company_id)), so a `cid` from another company
-- simply returns no rows. Idempotent.
--
-- Month convention: the axis is `occurred_on` (company_transactions have no
-- competence_date). "Settled" = status = 'settled'; "pending" = 'pending'.

-- MONTH BALANCE/RESULT: settled income and expenses for the month.
create or replace function public.assistant_company_saldo_mes(p_cid uuid, p_month date)
returns table (receitas numeric, despesas numeric, resultado numeric)
language sql
stable
security invoker
set search_path = public
as $$
  with b as (
    select date_trunc('month', p_month)::date as ini,
           (date_trunc('month', p_month) + interval '1 month')::date as fim
  )
  select
    coalesce(sum(t.amount) filter (where t.type = 'income'), 0)  as receitas,
    coalesce(sum(t.amount) filter (where t.type = 'expense'), 0) as despesas,
    coalesce(sum(t.amount) filter (where t.type = 'income'), 0)
      - coalesce(sum(t.amount) filter (where t.type = 'expense'), 0) as resultado
  from public.company_transactions t, b
  where t.company_id = p_cid
    and t.status = 'settled'
    and t.occurred_on >= b.ini
    and t.occurred_on <  b.fim;
$$;

-- BILLS PAYABLE/RECEIVABLE: pending totals and the overdue part (all months).
create or replace function public.assistant_company_aging(p_cid uuid)
returns table (a_pagar numeric, a_receber numeric, vencidas numeric)
language sql
stable
security invoker
set search_path = public
as $$
  select
    coalesce(sum(t.amount) filter (where t.type = 'expense'), 0) as a_pagar,
    coalesce(sum(t.amount) filter (where t.type = 'income'), 0)  as a_receber,
    coalesce(sum(t.amount) filter (
      where t.due_date is not null and t.due_date < current_date), 0) as vencidas
  from public.company_transactions t
  where t.company_id = p_cid
    and t.status = 'pending';
$$;

-- TOP EXPENSES: the [p_limit] categories with the highest settled expense in the month.
create or replace function public.assistant_company_top_gastos(
  p_cid uuid,
  p_month date,
  p_limit int default 5
)
returns table (categoria text, total numeric)
language sql
stable
security invoker
set search_path = public
as $$
  with b as (
    select date_trunc('month', p_month)::date as ini,
           (date_trunc('month', p_month) + interval '1 month')::date as fim
  )
  select coalesce(c.name, 'Sem categoria') as categoria, sum(t.amount) as total
  from public.company_transactions t
  left join public.company_categories c on c.id = t.category_id, b
  where t.company_id = p_cid
    and t.type = 'expense'
    and t.status = 'settled'
    and t.occurred_on >= b.ini
    and t.occurred_on <  b.fim
  group by coalesce(c.name, 'Sem categoria')
  order by total desc
  limit p_limit;
$$;
