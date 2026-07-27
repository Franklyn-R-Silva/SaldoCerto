-- SaldoCerto — migration 0038
-- RPCs de cálculo do "Assistente da empresa". Rode no SQL Editor após a 0037.
--
-- Mesmo padrão MSLR do assistente pessoal (0023): a Edge Function `ask-company`
-- só classifica a intenção; ESTAS funções fazem toda a matemática de forma
-- determinística. São `security invoker` + `search_path` fixo → rodam sob a RLS
-- de EMPRESA (is_company_member(company_id)), então um `cid` de outra empresa
-- simplesmente não retorna linhas. Idempotente.
--
-- Convenção de mês: eixo `occurred_on` (as company_transactions não têm
-- competence_date). "Realizado" = status = 'settled'; "pendente" = 'pending'.

-- SALDO/RESULTADO DO MÊS: receitas e despesas realizadas da competência do mês.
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

-- CONTAS A PAGAR/RECEBER: totais pendentes e a parcela já vencida (todos os meses).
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

-- TOP GASTOS: as [p_limit] categorias com maior despesa realizada no mês.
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
