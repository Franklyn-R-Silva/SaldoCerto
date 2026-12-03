-- SaldoCerto — calculation RPCs for the "Ask SaldoCerto" assistant
-- Run it in the Supabase SQL Editor. Idempotent. Depends on nothing beyond the base schema.
--
-- The MSLR pattern: the AI (Groq) only classifies the intent and extracts parameters;
-- THESE functions do ALL the math deterministically (the AI never calculates and never
-- touches the database). All of them are `security invoker` + pinned `search_path`, so
-- they run under the caller's RLS (auth.uid() = user_id) and never return another
-- account's data. The persona (Gemini) only formats the already computed JSON.
--
-- Month convention: the axis is the COMPETENCE month (competence_date), falling back to
-- occurred_on on old rows, same as the app's dashboard/budget.

-- SALDO_MES: salary + income - expenses for the competence month of [p_month].
create or replace function public.assistant_saldo_mes(p_month date)
returns table (salario numeric, receitas numeric, despesas numeric, saldo numeric)
language sql
stable
security invoker
set search_path = public
as $$
  with b as (
    select date_trunc('month', p_month)::date as ini,
           (date_trunc('month', p_month) + interval '1 month')::date as fim
  ),
  sal as (
    select coalesce(monthly_salary, 0) as salario
    from public.profiles where id = auth.uid()
  ),
  agg as (
    select
      coalesce(sum(t.amount) filter (where t.type = 'income'), 0)  as receitas,
      coalesce(sum(t.amount) filter (where t.type = 'expense'), 0) as despesas
    from public.transactions t, b
    where coalesce(t.competence_date, t.occurred_on) >= b.ini
      and coalesce(t.competence_date, t.occurred_on) <  b.fim
  )
  select sal.salario, agg.receitas, agg.despesas,
         sal.salario + agg.receitas - agg.despesas as saldo
  from sal, agg;
$$;

-- GASTO_POR_CATEGORIA: total and count of expenses in one category over the period.
create or replace function public.assistant_gasto_categoria(
  p_category_id uuid,
  p_start date,
  p_end date
)
returns table (total numeric, qtd bigint)
language sql
stable
security invoker
set search_path = public
as $$
  select coalesce(sum(t.amount), 0) as total, count(*) as qtd
  from public.transactions t
  where t.type = 'expense'
    and t.category_id = p_category_id
    and coalesce(t.competence_date, t.occurred_on) >= p_start
    and coalesce(t.competence_date, t.occurred_on) <  p_end;
$$;

-- GASTO_POR_TAG: total and count of expenses with one tag over the period.
create or replace function public.assistant_gasto_tag(
  p_tag text,
  p_start date,
  p_end date
)
returns table (total numeric, qtd bigint)
language sql
stable
security invoker
set search_path = public
as $$
  select coalesce(sum(t.amount), 0) as total, count(*) as qtd
  from public.transactions t
  where t.type = 'expense'
    and p_tag = any(t.tags)
    and coalesce(t.competence_date, t.occurred_on) >= p_start
    and coalesce(t.competence_date, t.occurred_on) <  p_end;
$$;

-- TOP_GASTOS: the [p_limit] categories with the highest expense over the period.
create or replace function public.assistant_top_gastos(
  p_start date,
  p_end date,
  p_limit int default 5
)
returns table (category_id uuid, total numeric, qtd bigint)
language sql
stable
security invoker
set search_path = public
as $$
  select t.category_id, sum(t.amount) as total, count(*) as qtd
  from public.transactions t
  where t.type = 'expense'
    and coalesce(t.competence_date, t.occurred_on) >= p_start
    and coalesce(t.competence_date, t.occurred_on) <  p_end
  group by t.category_id
  order by total desc
  limit p_limit;
$$;

-- PREVISAO_FIM_MES: projects the month's spending from the daily pace so far
-- ("at this pace, you end the month at R$ X"). Only makes sense for the current month.
create or replace function public.assistant_previsao(p_month date)
returns table (
  despesas_ate_agora numeric,
  dias_decorridos int,
  dias_no_mes int,
  projecao numeric,
  salario numeric
)
language sql
stable
security invoker
set search_path = public
as $$
  with b as (
    select date_trunc('month', p_month)::date as ini,
           (date_trunc('month', p_month) + interval '1 month')::date as fim
  ),
  dm as (
    select extract(day from (b.fim - interval '1 day'))::int as dias_no_mes,
           least(
             greatest(extract(day from current_date)::int, 1),
             extract(day from (b.fim - interval '1 day'))::int
           ) as dias_decorridos
    from b
  ),
  sal as (
    select coalesce(monthly_salary, 0) as salario
    from public.profiles where id = auth.uid()
  ),
  g as (
    select coalesce(sum(t.amount), 0) as despesas
    from public.transactions t, b
    where t.type = 'expense'
      and coalesce(t.competence_date, t.occurred_on) >= b.ini
      and coalesce(t.competence_date, t.occurred_on) <  b.fim
  )
  select g.despesas, dm.dias_decorridos, dm.dias_no_mes,
         round(g.despesas / dm.dias_decorridos * dm.dias_no_mes, 2) as projecao,
         sal.salario
  from g, dm, sal;
$$;
