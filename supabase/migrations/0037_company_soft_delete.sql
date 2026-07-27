-- SaldoCerto — migration 0037
-- Soft delete (arquivar) de empresas. Rode no SQL Editor do Supabase após a 0036.
--
-- Arquivar em vez de apagar: mais seguro que um DELETE em cascata irreversível.
-- Uma empresa arquivada some das listas de TODOS os membros (a policy de SELECT
-- de `companies` passa a exigir `deleted_at is null`), mas as linhas continuam no
-- banco para eventual recuperação/auditoria. Só o DONO arquiva, via a RPC
-- `archive_company` (SECURITY DEFINER). É idempotente.

-- ---------------------------------------------------------------------------
-- 1) Coluna de arquivamento + índice para empresas ativas
-- ---------------------------------------------------------------------------
alter table public.companies
  add column if not exists deleted_at timestamptz;

create index if not exists companies_active_idx
  on public.companies (owner_id)
  where deleted_at is null;

-- ---------------------------------------------------------------------------
-- 2) A leitura de companies esconde as arquivadas
-- ---------------------------------------------------------------------------
-- Substitui a policy da 0030: continua exigindo pertencimento, agora também que
-- a empresa não esteja arquivada. Assim ela desaparece para todos os membros.
drop policy if exists "companies readable by members" on public.companies;
create policy "companies readable by members" on public.companies for select
  using (public.is_company_member (id) and deleted_at is null);

-- ---------------------------------------------------------------------------
-- 3) RPC: só o dono arquiva a empresa
-- ---------------------------------------------------------------------------
-- SECURITY DEFINER para gravar `deleted_at`, validando explicitamente que quem
-- chama é o dono (a policy de UPDATE da 0030 também restringe ao dono, mas a RPC
-- deixa a regra num único lugar chamável pelo app).
create or replace function public.archive_company (cid uuid)
  returns void
  language plpgsql
  security definer
  set search_path = public
as $$
begin
  if not exists (
    select 1 from public.companies c
    where c.id = cid and c.owner_id = (select auth.uid())
  ) then
    raise exception 'only the owner can archive the company';
  end if;
  update public.companies set deleted_at = now () where id = cid;
end;
$$;

revoke execute on function public.archive_company (uuid) from anon;
grant execute on function public.archive_company (uuid) to authenticated;
