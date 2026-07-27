-- SaldoCerto — migration 0040
-- Hierarquia de usuários + centros de custo. Rode no SQL Editor depois da 0039.
--
-- Dois papéis novos (`gestor`, `financeiro`) e a estrutura de alocação por
-- departamento/projeto que o fluxo de aprovação (0041) usa para saber QUEM
-- aprova o QUÊ.
--
-- COMPATIBILIDADE — leia antes de mexer:
--   * O papel do colaborador continua gravado como 'member'. Só o rótulo pt-BR
--     é "Colaborador". Renomear o valor exigiria migrar dados sem ganho algum.
--   * `companies.access_mode` existe para NÃO quebrar quem já usa. Em 'flat'
--     (padrão, e o que toda empresa existente recebe) a visibilidade é a mesma
--     de hoje: todo membro lê e escreve tudo. A hierarquia só passa a valer
--     quando a empresa opta por 'hierarchy' nas configurações. Sem esse
--     interruptor, esta migration esconderia lançamentos de quem hoje os vê.
--
-- Idempotente.

-- ---------------------------------------------------------------------------
-- 1) companies: modo de acesso e obrigatoriedade de centro de custo
-- ---------------------------------------------------------------------------
alter table public.companies
  add column if not exists access_mode text not null default 'flat',
  add column if not exists require_cost_center boolean not null default false;

do $$
begin
  if not exists (
    select 1 from pg_constraint where conname = 'companies_access_mode_check'
  ) then
    alter table public.companies
      add constraint companies_access_mode_check
      check (access_mode in ('flat', 'hierarchy'));
  end if;
end $$;

-- ---------------------------------------------------------------------------
-- 2) Centros de custo (departamento ou projeto)
-- ---------------------------------------------------------------------------
-- Criada ANTES das colunas que a referenciam.
create table
  if not exists public.company_cost_centers (
    id uuid primary key default gen_random_uuid (),
    company_id uuid not null references public.companies (id) on delete cascade,
    -- Hierarquia opcional: "Comercial > Vendas SP". on delete set null para que
    -- apagar um pai não leve os filhos junto.
    parent_id uuid references public.company_cost_centers (id) on delete set null,
    name text not null,
    -- Código contábil, casa com o plano de contas do contador.
    code text,
    kind text not null default 'department' check (
      kind in ('department', 'project')
    ),
    monthly_budget numeric(14, 2),
    active boolean not null default true,
    created_at timestamptz not null default now ()
  );

create index if not exists company_cost_centers_company_idx
  on public.company_cost_centers (company_id);

-- Código é único DENTRO da empresa, mas só quando preenchido — vários centros
-- sem código não podem colidir entre si.
create unique index if not exists company_cost_centers_code_idx
  on public.company_cost_centers (company_id, code)
  where code is not null;

-- ---------------------------------------------------------------------------
-- 3) company_members: papéis novos, chefia, lotação e alçada
-- ---------------------------------------------------------------------------
alter table public.company_members
  drop constraint if exists company_members_role_check;

alter table public.company_members
  add constraint company_members_role_check check (
    role in ('owner', 'admin', 'financeiro', 'gestor', 'member')
  );

alter table public.company_members
  -- Quem aprova as despesas deste membro. Null = cai para owner/admin.
  add column if not exists manager_id uuid references auth.users (id) on delete set null,
  -- Centro de custo padrão do membro (pré-seleção no lançamento e escopo de
  -- visibilidade do gestor).
  add column if not exists cost_center_id uuid references public.company_cost_centers (id) on delete set null,
  -- Alçada: valor máximo que este membro pode aprovar. Null = sem limite.
  add column if not exists approval_limit numeric(14, 2);

create index if not exists company_members_manager_idx
  on public.company_members (company_id, manager_id);

-- ---------------------------------------------------------------------------
-- 4) company_transactions: alocação
-- ---------------------------------------------------------------------------
alter table public.company_transactions
  add column if not exists cost_center_id uuid references public.company_cost_centers (id) on delete set null;

create index if not exists company_transactions_cost_center_idx
  on public.company_transactions (company_id, cost_center_id);

-- ---------------------------------------------------------------------------
-- 5) Funções de apoio (mesmo padrão da 0030: SECURITY DEFINER + search_path)
-- ---------------------------------------------------------------------------
-- Lê o modo de acesso sem depender da policy de select de `companies` (senão a
-- policy de company_transactions dependeria da de companies, e uma alimentaria
-- a outra). Devolve 'flat' para id inexistente: o padrão seguro é o permissivo
-- de hoje, e a checagem de pertencimento acontece antes em quem chama.
create or replace function public.company_access_mode (cid uuid)
  returns text
  language sql
  stable
  security definer
  set search_path = public
as $$
  select coalesce(
    (select c.access_mode from public.companies c where c.id = cid),
    'flat'
  );
$$;

-- Papel do usuário ATUAL na empresa (null se não for membro).
create or replace function public.company_role_of (cid uuid)
  returns text
  language sql
  stable
  security definer
  set search_path = public
as $$
  select m.role
  from public.company_members m
  where m.company_id = cid and m.user_id = (select auth.uid());
$$;

-- Regra de visibilidade de UM lançamento. É o coração da hierarquia:
--   flat                      → todo membro vê tudo (comportamento atual)
--   owner/admin/financeiro    → veem tudo
--   autor                     → sempre vê o que lançou
--   gestor                    → vê o de quem se reporta a ele e o do seu centro
--   member (colaborador)      → só o que ele mesmo lançou
create or replace function public.can_see_company_tx (
  cid uuid,
  tx_created_by uuid,
  tx_cost_center uuid
)
  returns boolean
  language sql
  stable
  security definer
  set search_path = public
as $$
  select case
    when not public.is_company_member (cid) then false
    when public.company_access_mode (cid) = 'flat' then true
    when public.company_role_of (cid) in ('owner', 'admin', 'financeiro') then true
    when tx_created_by = (select auth.uid()) then true
    when public.company_role_of (cid) = 'gestor' then (
      exists (
        select 1 from public.company_members m
        where m.company_id = cid
          and m.user_id = tx_created_by
          and m.manager_id = (select auth.uid())
      )
      or (
        tx_cost_center is not null
        and exists (
          select 1 from public.company_members m
          where m.company_id = cid
            and m.user_id = (select auth.uid())
            and m.cost_center_id = tx_cost_center
        )
      )
    )
    else false
  end;
$$;

-- ---------------------------------------------------------------------------
-- 6) Centro de custo obrigatório — no BANCO, não na tela
-- ---------------------------------------------------------------------------
-- Validar só no formulário não adianta: o PostgREST aceita insert direto com a
-- chave anon. Quem decide é o trigger.
create or replace function public.enforce_cost_center ()
  returns trigger
  language plpgsql
  security definer
  set search_path = public
as $$
begin
  -- Num UPDATE que não mexe na alocação, deixa passar. Sem isso, ligar a
  -- obrigatoriedade travaria QUALQUER edição de lançamento antigo sem centro
  -- de custo — inclusive as RPCs de aprovação da 0041, que só tocam no status.
  if tg_op = 'UPDATE' and new.cost_center_id is not distinct from old.cost_center_id then
    return new;
  end if;

  if new.cost_center_id is null and exists (
    select 1 from public.companies c
    where c.id = new.company_id and c.require_cost_center
  ) then
    raise exception 'cost_center_required'
      using errcode = 'check_violation';
  end if;
  return new;
end;
$$;

drop trigger if exists on_company_tx_cost_center on public.company_transactions;
create trigger on_company_tx_cost_center
  before insert or update on public.company_transactions
  for each row execute function public.enforce_cost_center ();

-- Gatilho não é RPC.
revoke execute on function public.enforce_cost_center () from anon, authenticated;

-- ---------------------------------------------------------------------------
-- 7) RLS
-- ---------------------------------------------------------------------------
alter table public.company_cost_centers enable row level security;

-- Todo membro LÊ os centros (precisa para preencher o seletor do lançamento);
-- só owner/admin/financeiro criam e mantêm.
drop policy if exists "cost centers readable by members" on public.company_cost_centers;
create policy "cost centers readable by members" on public.company_cost_centers for select
  using (public.is_company_member (company_id));

drop policy if exists "cost centers managed by admins" on public.company_cost_centers;
create policy "cost centers managed by admins" on public.company_cost_centers for all
  using (
    public.has_company_role (company_id, array['owner', 'admin', 'financeiro'])
  )
  with check (
    public.has_company_role (company_id, array['owner', 'admin', 'financeiro'])
  );

-- company_members: faltava policy de UPDATE desde a 0030 — sem ela é impossível
-- atribuir papel, chefia ou alçada. owner/admin gerenciam, com duas travas:
-- ninguém mexe na linha do dono, e ninguém se promove a 'owner'.
drop policy if exists "members updated by admins" on public.company_members;
create policy "members updated by admins" on public.company_members for update
  using (
    public.has_company_role (company_id, array['owner', 'admin'])
    and role <> 'owner'
  )
  with check (
    public.has_company_role (company_id, array['owner', 'admin'])
    and role <> 'owner'
  );

-- Mesma trava na remoção: o dono não pode ser removido do próprio quadro.
drop policy if exists "members removable by admins" on public.company_members;
create policy "members removable by admins" on public.company_members for delete
  using (
    public.has_company_role (company_id, array['owner', 'admin'])
    and role <> 'owner'
  );

-- company_transactions: a policy única "for all" da 0030 vira quatro, porque
-- ler e escrever passam a ter regras diferentes.
drop policy if exists "company transactions by members" on public.company_transactions;

drop policy if exists "company tx select" on public.company_transactions;
create policy "company tx select" on public.company_transactions for select
  using (
    public.can_see_company_tx (company_id, created_by, cost_center_id)
  );

-- Em 'hierarchy' o lançamento nasce no nome de quem lança; em 'flat' segue como
-- era (o cliente já preenche created_by, mas linhas antigas podem ter null).
drop policy if exists "company tx insert" on public.company_transactions;
create policy "company tx insert" on public.company_transactions for insert
  with check (
    public.is_company_member (company_id)
    and (
      public.company_access_mode (company_id) = 'flat'
      or created_by = (select auth.uid())
    )
  );

drop policy if exists "company tx update" on public.company_transactions;
create policy "company tx update" on public.company_transactions for update
  using (
    public.can_see_company_tx (company_id, created_by, cost_center_id)
  )
  with check (public.is_company_member (company_id));

drop policy if exists "company tx delete" on public.company_transactions;
create policy "company tx delete" on public.company_transactions for delete
  using (
    public.is_company_member (company_id)
    and (
      public.company_access_mode (company_id) = 'flat'
      or public.company_role_of (company_id) in ('owner', 'admin', 'financeiro')
      or created_by = (select auth.uid())
    )
  );
