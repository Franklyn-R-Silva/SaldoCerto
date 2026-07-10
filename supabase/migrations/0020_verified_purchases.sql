-- SaldoCerto — antifraude de compra: vínculo purchaseToken → conta
-- Rode no SQL Editor do Supabase. Idempotente.
--
-- Motivo: a Edge Function `verify-purchase` valida a compra no Google Play, mas
-- sozinha não impede que o MESMO purchaseToken seja reenviado por contas
-- diferentes (compra 1x, libera Pro em várias). Esta tabela registra qual conta
-- resgatou cada token; a function rejeita se o token já pertence a outra conta.
--
-- Só o service_role (dentro da Edge Function) escreve/lê aqui. RLS habilitado
-- SEM policies = nega tudo para anon/authenticated; o service_role ignora RLS.

create table if not exists public.verified_purchases (
  purchase_token text primary key,
  user_id        uuid not null references auth.users (id) on delete cascade,
  product_id     text not null,
  order_id       text,
  verified_at    timestamptz not null default now()
);

create index if not exists verified_purchases_user_idx
  on public.verified_purchases (user_id);

alter table public.verified_purchases enable row level security;
-- Nenhuma policy: clientes (anon/authenticated) não têm acesso; apenas o
-- service_role, que bypassa RLS, manipula esta tabela.
