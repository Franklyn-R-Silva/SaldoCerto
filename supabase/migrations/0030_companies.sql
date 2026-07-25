-- SaldoCerto — migration 0030
-- Modo Empresa (multiusuário). Rode no SQL Editor do Supabase depois da 0029.
--
-- Cria um "segundo app" dentro do mesmo projeto: tabelas de EMPRESA, isoladas
-- das tabelas PESSOAIS. Regras de comunicação:
--   * COMUNICA   → dados de uma empresa entre os MEMBROS dessa empresa.
--   * NÃO COMUNICA → Pessoal ↔ Empresa nunca se cruzam (RLS distinta). A única
--                    ponte é a identidade (o mesmo auth.users.id participa dos dois).
--
-- Segurança: as tabelas de empresa NÃO usam `auth.uid() = user_id`; usam
-- pertencimento à empresa via as funções SECURITY DEFINER abaixo. Elas são
-- STABLE e definem search_path fixo (segue o padrão da 0011/0018). São chamadas
-- DENTRO das policies, então continuam executáveis por `authenticated`.
-- É idempotente.

-- ---------------------------------------------------------------------------
-- 1) Tabelas
-- ---------------------------------------------------------------------------
create table
  if not exists public.companies (
    id uuid primary key default gen_random_uuid (),
    owner_id uuid not null references auth.users (id) on delete cascade,
    name text not null,
    cnpj text,
    -- Regime tributário: informa faturamento/imposto na home da empresa.
    tax_regime text not null default 'none' check (
      tax_regime in ('none', 'mei', 'simples')
    ),
    created_at timestamptz not null default now ()
  );

create index if not exists companies_owner_idx on public.companies (owner_id);

create table
  if not exists public.company_members (
    company_id uuid not null references public.companies (id) on delete cascade,
    user_id uuid not null references auth.users (id) on delete cascade,
    role text not null default 'member' check (
      role in ('owner', 'admin', 'member')
    ),
    created_at timestamptz not null default now (),
    primary key (company_id, user_id)
  );

create index if not exists company_members_user_idx
  on public.company_members (user_id);

create table
  if not exists public.company_categories (
    id uuid primary key default gen_random_uuid (),
    company_id uuid not null references public.companies (id) on delete cascade,
    name text not null,
    color bigint not null default 4280192602, -- 0xFF1E8E5A
    icon text not null default 'wallet',
    monthly_limit numeric(14, 2),
    created_at timestamptz not null default now ()
  );

create index if not exists company_categories_company_idx
  on public.company_categories (company_id);

create table
  if not exists public.company_transactions (
    id uuid primary key default gen_random_uuid (),
    company_id uuid not null references public.companies (id) on delete cascade,
    created_by uuid references auth.users (id) on delete set null,
    category_id uuid references public.company_categories (id) on delete set null,
    amount numeric(14, 2) not null,
    description text not null default '',
    occurred_on date not null default current_date,
    type text not null default 'expense' check (type in ('expense', 'income')),
    -- Contas a pagar/receber: vencimento e status do lançamento.
    due_date date,
    status text not null default 'settled' check (
      status in ('settled', 'pending')
    ),
    created_at timestamptz not null default now ()
  );

create index if not exists company_transactions_company_occurred_idx
  on public.company_transactions (company_id, occurred_on);
create index if not exists company_transactions_category_idx
  on public.company_transactions (category_id);
create index if not exists company_transactions_due_idx
  on public.company_transactions (company_id, due_date);

create table
  if not exists public.company_recurring_bills (
    id uuid primary key default gen_random_uuid (),
    company_id uuid not null references public.companies (id) on delete cascade,
    category_id uuid references public.company_categories (id) on delete set null,
    name text not null,
    amount numeric(14, 2) not null,
    type text not null default 'expense' check (type in ('expense', 'income')),
    due_day int check (due_day between 1 and 31),
    active boolean not null default true,
    created_at timestamptz not null default now ()
  );

create index if not exists company_recurring_company_idx
  on public.company_recurring_bills (company_id);

-- ---------------------------------------------------------------------------
-- 2) Funções de pertencimento (SECURITY DEFINER, evitam recursão de RLS)
-- ---------------------------------------------------------------------------
-- Consultam company_members SEM disparar a RLS de company_members (senão a
-- policy se auto-referenciaria). São a base de TODA policy de empresa.
create or replace function public.is_company_member (cid uuid)
  returns boolean
  language sql
  stable
  security definer
  set search_path = public
as $$
  select exists (
    select 1 from public.company_members m
    where m.company_id = cid and m.user_id = (select auth.uid())
  );
$$;

create or replace function public.has_company_role (cid uuid, roles text[])
  returns boolean
  language sql
  stable
  security definer
  set search_path = public
as $$
  select exists (
    select 1 from public.company_members m
    where m.company_id = cid
      and m.user_id = (select auth.uid())
      and m.role = any (roles)
  );
$$;

-- ---------------------------------------------------------------------------
-- 3) Trigger: ao criar empresa, cria o vínculo do dono como 'owner'
-- ---------------------------------------------------------------------------
create or replace function public.handle_new_company ()
  returns trigger
  language plpgsql
  security definer
  set search_path = public
as $$
begin
  insert into public.company_members (company_id, user_id, role)
  values (new.id, new.owner_id, 'owner')
  on conflict (company_id, user_id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_company_created on public.companies;
create trigger on_company_created
  after insert on public.companies
  for each row execute function public.handle_new_company ();

-- Funções de gatilho/manutenção não devem ser chamáveis via /rest/v1/rpc.
revoke execute on function public.handle_new_company () from anon, authenticated;

-- ---------------------------------------------------------------------------
-- 4) RLS
-- ---------------------------------------------------------------------------
alter table public.companies enable row level security;
alter table public.company_members enable row level security;
alter table public.company_categories enable row level security;
alter table public.company_transactions enable row level security;
alter table public.company_recurring_bills enable row level security;

-- companies: membros leem; qualquer autenticado cria a própria (owner = ele);
-- só o dono edita/exclui.
drop policy if exists "companies readable by members" on public.companies;
create policy "companies readable by members" on public.companies for select
  using (public.is_company_member (id));

drop policy if exists "companies insert own" on public.companies;
create policy "companies insert own" on public.companies for insert
  with check ((select auth.uid()) = owner_id);

drop policy if exists "companies owner manages" on public.companies;
create policy "companies owner manages" on public.companies for update
  using ((select auth.uid()) = owner_id)
  with check ((select auth.uid()) = owner_id);

drop policy if exists "companies owner deletes" on public.companies;
create policy "companies owner deletes" on public.companies for delete
  using ((select auth.uid()) = owner_id);

-- company_members: membros leem o quadro da empresa; owner/admin gerenciam.
-- A leitura da PRÓPRIA linha é sempre permitida (base para is_company_member
-- via SECURITY DEFINER, mas também garante que um membro se enxergue).
drop policy if exists "members readable by company" on public.company_members;
create policy "members readable by company" on public.company_members for select
  using (user_id = (select auth.uid()) or public.is_company_member (company_id));

drop policy if exists "members managed by admins" on public.company_members;
create policy "members managed by admins" on public.company_members for insert
  with check (public.has_company_role (company_id, array['owner', 'admin']));

drop policy if exists "members removable by admins" on public.company_members;
create policy "members removable by admins" on public.company_members for delete
  using (public.has_company_role (company_id, array['owner', 'admin']));

-- Dados da empresa: qualquer membro lê e escreve (v1). Papéis finos depois.
drop policy if exists "company categories by members" on public.company_categories;
create policy "company categories by members" on public.company_categories for all
  using (public.is_company_member (company_id))
  with check (public.is_company_member (company_id));

drop policy if exists "company transactions by members" on public.company_transactions;
create policy "company transactions by members" on public.company_transactions for all
  using (public.is_company_member (company_id))
  with check (public.is_company_member (company_id));

drop policy if exists "company recurring by members" on public.company_recurring_bills;
create policy "company recurring by members" on public.company_recurring_bills for all
  using (public.is_company_member (company_id))
  with check (public.is_company_member (company_id));
