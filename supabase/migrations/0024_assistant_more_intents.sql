-- SaldoCerto — RPCs extras do assistente: comparar meses + listar transações
-- Rode no SQL Editor do Supabase. Idempotente. Complementa a 0023.
--
-- Mesmo padrão MSLR: `security invoker` + search_path fixo → rodam sob a RLS do
-- chamador (auth.uid() = user_id). A IA só classifica a intenção; estas funções
-- fazem a conta exata. Ver dev-docs/plano-implementacao/02-ASSISTENTE-IA-MSLR.md.

-- COMPARA_MESES: despesas do mês A vs mês B (competência) e a diferença.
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

-- LISTA_TRANSACOES: despesas de uma categoria no período, mais recentes primeiro.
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
