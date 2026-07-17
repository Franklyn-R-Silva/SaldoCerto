-- SaldoCerto — migration 0029: performance da RLS de assistant_conversations
-- Rode no SQL Editor do Supabase. Idempotente, não altera dados nem a semântica.
--
-- O advisor de performance (0003 auth_rls_initplan) aponta que a policy chama
-- `auth.uid()` uma vez POR LINHA. Envolver em subquery `(select auth.uid())` faz
-- o Postgres avaliar a função UMA vez por query (initplan), não por linha — mesma
-- regra de acesso, melhor plano em escala. Ver:
-- https://supabase.com/docs/guides/database/postgres/row-level-security#call-functions-with-select

drop policy if exists "assistant conversations are self-owned"
  on public.assistant_conversations;
create policy "assistant conversations are self-owned"
  on public.assistant_conversations for all
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);
