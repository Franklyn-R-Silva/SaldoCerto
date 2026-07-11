-- SaldoCerto — RPCs do assistente "conselheiro": orçamento por categoria e
-- possíveis erros (gastos fora do padrão). Rode no SQL Editor. Idempotente.
--
-- Mesmo padrão MSLR: `security invoker` + search_path fixo → rodam sob a RLS do
-- chamador (auth.uid() = user_id). Alimentam o intent CONSELHO para respostas
-- como "onde devo cortar?", "quanto devo gastar?", "algum dado incorreto?".

-- ORÇAMENTO: limite x gasto (transações de despesa) por categoria no mês.
create or replace function public.assistant_orcamento(p_month date)
returns table (categoria text, limite numeric, gasto numeric)
language sql
stable
security invoker
set search_path = public
as $$
  select
    c.name,
    c.monthly_limit,
    coalesce(sum(t.amount), 0) as gasto
  from public.categories c
  left join public.transactions t
    on t.category_id = c.id
   and t.type = 'expense'
   and t.transfer_group is null
   and coalesce(t.competence_date, t.occurred_on) >= date_trunc('month', p_month)::date
   and coalesce(t.competence_date, t.occurred_on) <  (date_trunc('month', p_month) + interval '1 month')::date
  group by c.id, c.name, c.monthly_limit
  having c.monthly_limit > 0 or coalesce(sum(t.amount), 0) > 0
  order by coalesce(sum(t.amount), 0) desc;
$$;

-- POSSÍVEIS ERROS: despesas muito acima da média da própria categoria no período
-- (>= 3x a média, e a categoria tem ao menos 3 lançamentos) — candidatas a
-- dígito a mais / categoria errada. A IA sugere revisar, sem afirmar.
create or replace function public.assistant_anomalias(p_start date, p_end date)
returns table (description text, amount numeric, categoria text, occurred_on date)
language sql
stable
security invoker
set search_path = public
as $$
  with base as (
    select
      t.description, t.amount, t.category_id, t.occurred_on,
      avg(t.amount)  over (partition by t.category_id) as media_cat,
      count(*)       over (partition by t.category_id) as n_cat
    from public.transactions t
    where t.type = 'expense'
      and t.transfer_group is null
      and coalesce(t.competence_date, t.occurred_on) >= p_start
      and coalesce(t.competence_date, t.occurred_on) <  p_end
  )
  select
    b.description,
    b.amount,
    coalesce(c.name, 'Sem categoria') as categoria,
    b.occurred_on
  from base b
  left join public.categories c on c.id = b.category_id
  where b.n_cat >= 3
    and b.media_cat > 0
    and b.amount >= 3 * b.media_cat
  order by b.amount desc
  limit 5;
$$;
