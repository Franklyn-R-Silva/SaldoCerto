-- SaldoCerto — migration 0036
-- Fase 2 (lançamentos): método de pagamento + marca de pró-labore.
-- Rode no SQL Editor do Supabase depois da 0035. Idempotente.
--
-- `payment_method` classifica COMO o dinheiro entrou/saiu (base para filtros).
-- `is_pro_labore` separa a retirada de pró-labore das demais despesas — ela tem
-- efeito de INSS/IRRF (distinta de distribuição de lucros). NÃO calculamos
-- encargos aqui; é só uma classificação para o painel.

alter table public.company_transactions
  add column if not exists payment_method text
    check (
      payment_method in (
        'dinheiro', 'pix', 'debito', 'credito', 'boleto', 'transferencia', 'cheque'
      )
    );

alter table public.company_transactions
  add column if not exists is_pro_labore boolean not null default false;
