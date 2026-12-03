-- SaldoCerto — migration 0035
-- Tax engine (PR3): reference table of tax rates per regime + CNAE.
-- Run it in the Supabase SQL Editor after 0034. Idempotent.
--
-- `company_tax_rates` is global REFERENCE data (it does not belong to a company): it
-- stores the tax estimate per regime (the MEI fixed monthly DAS and the Simples
-- rate) so the revenue panel stops using values hard-coded in the app.
-- IT IS STILL AN ESTIMATE: the official values change by year/annex/CNAE and
-- should be checked by an accountant. Only the service_role writes; any
-- authenticated user reads.

-- 1) CNAE on the company record (optional).
alter table public.companies
  add column if not exists cnae text;

-- 2) Tax rate table (reference).
create table
  if not exists public.company_tax_rates (
    id uuid primary key default gen_random_uuid (),
    regime text not null check (regime in ('mei', 'simples')),
    label text not null,
    monthly_fixed numeric(14, 2) not null default 0, -- fixed monthly DAS (MEI)
    rate numeric(6, 4) not null default 0, -- estimated rate (Simples)
    annual_ceiling numeric(14, 2), -- annual ceiling of the regime
    effective_from date not null default current_date,
    active boolean not null default true,
    created_at timestamptz not null default now ()
  );

create index if not exists company_tax_rates_regime_idx
  on public.company_tax_rates (regime)
  where active;

alter table public.company_tax_rates enable row level security;

-- Readable by any authenticated user (it is reference data, not sensitive).
drop policy if exists "tax rates readable by authenticated" on public.company_tax_rates;
create policy "tax rates readable by authenticated" on public.company_tax_rates for
select
  to authenticated using (true);

-- 3) Seed with the current estimates (only inserts if there is no active row yet).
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
