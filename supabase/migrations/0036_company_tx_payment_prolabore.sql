-- SaldoCerto — migration 0036
-- Phase 2 (entries): payment method + pro-labore flag.
-- Run it in the Supabase SQL Editor after 0035. Idempotent.
--
-- `payment_method` classifies HOW the money came in/went out (base for filters).
-- `is_pro_labore` separates the owner's pro-labore withdrawal from other expenses: it
-- has INSS/IRRF effects (different from profit distribution). We do NOT compute
-- payroll charges here; it is only a classification for the dashboard.

alter table public.company_transactions
  add column if not exists payment_method text
    check (
      payment_method in (
        'dinheiro', 'pix', 'debito', 'credito', 'boleto', 'transferencia', 'cheque'
      )
    );

alter table public.company_transactions
  add column if not exists is_pro_labore boolean not null default false;
