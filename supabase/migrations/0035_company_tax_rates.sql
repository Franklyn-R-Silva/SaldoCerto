-- SaldoCerto — migration 0035
-- Motor fiscal (PR3): tabela de referência de alíquotas por regime + CNAE.
-- Rode no SQL Editor do Supabase depois da 0034. Idempotente.
--
-- `company_tax_rates` é dado de REFERÊNCIA global (não é de uma empresa): guarda
-- a estimativa de tributo por regime — DAS fixo mensal do MEI e alíquota do
-- Simples — para o painel de faturamento parar de usar valores fixos no código.
-- CONTINUA SENDO ESTIMATIVA: os valores oficiais mudam por ano/anexo/CNAE e
-- devem ser validados por contador. Só o service_role escreve; qualquer usuário
-- autenticado lê.

-- 1) CNAE no cadastro da empresa (opcional).
alter table public.companies
  add column if not exists cnae text;

-- 2) Tabela de alíquotas (referência).
create table
  if not exists public.company_tax_rates (
    id uuid primary key default gen_random_uuid (),
    regime text not null check (regime in ('mei', 'simples')),
    label text not null,
    monthly_fixed numeric(14, 2) not null default 0, -- DAS fixo mensal (MEI)
    rate numeric(6, 4) not null default 0, -- alíquota estimada (Simples)
    annual_ceiling numeric(14, 2), -- teto anual do regime
    effective_from date not null default current_date,
    active boolean not null default true,
    created_at timestamptz not null default now ()
  );

create index if not exists company_tax_rates_regime_idx
  on public.company_tax_rates (regime)
  where active;

alter table public.company_tax_rates enable row level security;

-- Leitura para qualquer usuário autenticado (é referência, não dado sensível).
drop policy if exists "tax rates readable by authenticated" on public.company_tax_rates;
create policy "tax rates readable by authenticated" on public.company_tax_rates for
select
  to authenticated using (true);

-- 3) Seed das estimativas atuais (só insere se ainda não houver linha ativa).
insert into
  public.company_tax_rates (regime, label, monthly_fixed, rate, annual_ceiling)
select
  'mei',
  'MEI — DAS fixo (estimativa)',
  76.00,
  0,
  81000
where
  not exists (
    select 1 from public.company_tax_rates where regime = 'mei' and active
  );

insert into
  public.company_tax_rates (regime, label, monthly_fixed, rate, annual_ceiling)
select
  'simples',
  'Simples Nacional — Anexo I (estimativa)',
  0,
  0.06,
  4800000
where
  not exists (
    select 1 from public.company_tax_rates where regime = 'simples' and active
  );
