-- SaldoCerto — endurecimento de segurança e performance do banco
-- Corrige TODOS os avisos do Supabase Database Linter (security + performance).
-- Rode no SQL Editor do Supabase. É idempotente e não altera dados.
--
-- Origem dos avisos (get_advisors):
--   SEGURANÇA
--     0011 function_search_path_mutable  → set_transaction_competence
--     0028/0029 SECURITY DEFINER exposto → handle_new_user, delete_user,
--               rls_auto_enable executáveis via /rest/v1/rpc por anon/authenticated
--   PERFORMANCE
--     0001 unindexed_foreign_keys → transactions.category_id, transactions.account_id,
--               recurring_bills.category_id
--     0003 auth_rls_initplan → toda policy usa auth.uid() reavaliado por linha;
--               trocar por (select auth.uid()) avalia uma vez por query
--     0005 unused_index → índices nunca usados (mantidos: a app usa tags/transferência,
--               só não houve tráfego ainda — NÃO removemos aqui)

-- ---------------------------------------------------------------------------
-- 1) SEGURANÇA — fixar search_path da função de gatilho (0011)
-- ---------------------------------------------------------------------------
-- Reafirma o search_path imutável. (handle_new_user e delete_user já o definem.)
alter function public.set_transaction_competence() set search_path = public;

-- ---------------------------------------------------------------------------
-- 2) SEGURANÇA — tirar funções SECURITY DEFINER da API pública (0028/0029)
-- ---------------------------------------------------------------------------
-- São funções de gatilho/manutenção: NÃO devem ser chamáveis via PostgREST.
-- Revogar EXECUTE de anon/authenticated remove-as do endpoint /rest/v1/rpc.
-- (O trigger continua rodando — triggers não dependem de GRANT ao chamador.)
revoke execute on function public.handle_new_user()           from anon, authenticated;
revoke execute on function public.set_transaction_competence() from anon, authenticated;
do $$
begin
  if exists (select 1 from pg_proc where proname = 'rls_auto_enable'
             and pronamespace = 'public'::regnamespace) then
    execute 'revoke execute on function public.rls_auto_enable() from anon, authenticated';
  end if;
end $$;
-- delete_user É chamada pelo app (exclusão de conta). Mantém-se executável só
-- para o usuário logado; a própria função valida auth.uid() internamente.
-- (Nenhuma revogação aqui — apenas garantimos que anon não a alcança.)
revoke execute on function public.delete_user() from anon;

-- ---------------------------------------------------------------------------
-- 3) PERFORMANCE — índices de chave estrangeira faltantes (0001)
-- ---------------------------------------------------------------------------
create index if not exists transactions_category_id_idx
  on public.transactions (category_id);
create index if not exists transactions_account_id_idx
  on public.transactions (account_id);
create index if not exists recurring_bills_category_id_idx
  on public.recurring_bills (category_id);

-- ---------------------------------------------------------------------------
-- 4) PERFORMANCE — RLS initplan: envolver auth.uid() em subquery (0003)
-- ---------------------------------------------------------------------------
-- (select auth.uid()) é avaliado uma vez por query em vez de por linha.
-- Recria cada policy self-owned preservando a semântica exata.

drop policy if exists "profiles are self-owned" on public.profiles;
create policy "profiles are self-owned" on public.profiles for all
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

drop policy if exists "categories are self-owned" on public.categories;
create policy "categories are self-owned" on public.categories for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "transactions are self-owned" on public.transactions;
create policy "transactions are self-owned" on public.transactions for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "recurring bills are self-owned" on public.recurring_bills;
create policy "recurring bills are self-owned" on public.recurring_bills for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "savings goals are self-owned" on public.savings_goals;
create policy "savings goals are self-owned" on public.savings_goals for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

drop policy if exists "accounts are self-owned" on public.accounts;
create policy "accounts are self-owned" on public.accounts for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

-- Aviso restante (não corrigível por SQL):
--   auth_leaked_password_protection → ative em Authentication → Providers → Email
--   ("Prevent use of leaked passwords", checagem HaveIBeenPwned).
