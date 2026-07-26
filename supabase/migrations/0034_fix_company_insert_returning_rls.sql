-- SaldoCerto — migration 0034
-- Fix: criar empresa falhava com
--   "new row violates row-level security policy for table \"companies\"" (42501).
--
-- Causa: o app faz `insert(...).select('id').single()`, ou seja INSERT ... RETURNING.
-- Com RLS, o Postgres aplica a policy de SELECT na linha retornada. A policy era
-- apenas `is_company_member(id)`, que exige um vínculo em company_members — mas o
-- vínculo do dono só é criado pelo trigger AFTER INSERT `handle_new_company`, que
-- roda DEPOIS da checagem de visibilidade do RETURNING. Resultado: a linha recém
-- inserida não passava na policy de SELECT e o INSERT inteiro era rejeitado.
-- (Sintoma: `public.companies` com 0 linhas — nunca funcionou para ninguém.)
--
-- Correção: permitir que o DONO leia a própria empresa direto pelo owner_id (que
-- já está na linha), então o RETURNING passa na hora, sem depender do trigger.
-- Também é semanticamente correto — o dono sempre deve enxergar a própria empresa.
-- Idempotente.

drop policy if exists "companies readable by members" on public.companies;
create policy "companies readable by members" on public.companies for select
  using (
    owner_id = (select auth.uid())
    or public.is_company_member (id)
  );
