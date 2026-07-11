-- SaldoCerto — RPCs de cálculo do assistente "Pergunte ao SaldoCerto"
-- Rode no SQL Editor do Supabase. Idempotente. Depende de nada além do schema base.
--
-- O padrão MSLR: a IA (Groq) só classifica a intenção e extrai parâmetros; ESTAS
-- funções fazem TODA a matemática de forma determinística (a IA nunca calcula, nem
-- toca o banco). Todas são `security invoker` + `search_path` fixo → rodam sob a RLS
-- do chamador (auth.uid() = user_id), então nunca retornam dado de outra conta.
-- A persona (Gemini) só formata o JSON já calculado. Ver
-- dev-docs/plano-implementacao/02-ASSISTENTE-IA-MSLR.md.
--
-- Convenção de mês: o eixo é a COMPETÊNCIA (competence_date), com fallback para
-- occurred_on em linhas antigas — igual ao dashboard/orçamento do app.

-- SALDO_MES: salário + receitas - despesas da competência do mês de [p_month].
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

-- GASTO_POR_CATEGORIA: total e quantidade de despesas de uma categoria no período.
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

-- GASTO_POR_TAG: total e quantidade de despesas com uma etiqueta no período.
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

-- TOP_GASTOS: as [p_limit] categorias com maior despesa no período.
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

-- PREVISAO_FIM_MES: projeta o gasto do mês pelo ritmo diário até agora
-- ("neste ritmo, você fecha o mês em R$ X"). Só faz sentido para o mês corrente.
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
