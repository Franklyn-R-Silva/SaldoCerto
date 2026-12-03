-- SaldoCerto — assistant RPCs: savings, account balances and goals.
-- Run it in the SQL Editor. Idempotent. Same MSLR pattern (`security invoker` +
-- pinned search_path → under the caller's RLS).

-- Monthly SAVINGS: net amount moved into SAVINGS accounts via transfer
-- (incoming leg = deposit; outgoing = withdrawal). Can be negative.
create or replace function public.assistant_poupanca(p_month date)
returns table (poupado numeric)
language sql
stable
security invoker
set search_path = public
as $$
  select coalesce(sum(
    case when t.type = 'income' then t.amount else -t.amount end
  ), 0) as poupado
  from public.transactions t
  join public.accounts a on a.id = t.account_id
  where t.transfer_group is not null
    and a.type = 'savings'
    and coalesce(t.competence_date, t.occurred_on) >= date_trunc('month', p_month)::date
    and coalesce(t.competence_date, t.occurred_on) <  (date_trunc('month', p_month) + interval '1 month')::date;
$$;

-- ACCOUNT BALANCES (wallets, except cards): opening balance + inflows − outflows
-- of every entry in that account (transfers included).
create or replace function public.assistant_contas()
returns table (conta text, saldo numeric)
language sql
stable
security invoker
set search_path = public
as $$
  select
    a.name as conta,
    a.opening_balance + coalesce(sum(
      case when t.type = 'income' then t.amount else -t.amount end
    ), 0) as saldo
  from public.accounts a
  left join public.transactions t on t.account_id = a.id
  where a.type <> 'credit_card'
  group by a.id, a.name, a.opening_balance
  order by saldo desc;
$$;

-- Savings GOALS: saved × target and progress (%).
create or replace function public.assistant_metas()
returns table (meta text, guardado numeric, alvo numeric, progresso numeric)
language sql
stable
security invoker
set search_path = public
as $$
  select
    g.name as meta,
    g.saved_amount as guardado,
    g.target_amount as alvo,
    case when g.target_amount > 0
      then round(100 * g.saved_amount / g.target_amount)
      else 0 end as progresso
  from public.savings_goals g
  order by (case when g.target_amount > 0 then g.saved_amount / g.target_amount else 0 end) desc;
$$;
