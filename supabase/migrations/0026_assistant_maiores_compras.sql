-- SaldoCerto — RPC do assistente: maiores COMPRAS individuais (com descrição).
-- Rode no SQL Editor do Supabase. Idempotente. Complementa a 0023/0024.
--
-- Diferente de assistant_top_gastos (que agrega por CATEGORIA), esta retorna as
-- TRANSAÇÕES individuais mais caras — para responder "qual a compra mais cara?"
-- com o NOME da compra. Mesmo padrão MSLR: `security invoker` + search_path fixo
-- → roda sob a RLS do chamador (auth.uid() = user_id). Exclui transferências.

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
