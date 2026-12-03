-- 0044: drop the database objects of features removed from the app
--
-- The app no longer has paid plans or AI assistants, and nothing in it reads
-- or calls these objects anymore. This removes them so the schema matches the
-- code:
--   - profiles.plan and its 0043 guard trigger (paid plans, 0013/0043)
--   - verified_purchases (Play Billing anti-fraud, 0020)
--   - transactions.embedding, match_transactions and the vector extension
--     (semantic search for the assistant, 0022)
--   - the assistant_* RPCs (0023, 0024, 0026, 0027, 0028, 0038)
--   - assistant_conversations (assistant chat history, 0025/0029)
--
-- DATA LOSS: this deletes the stored assistant chat history, the purchase
-- tokens and each profile's plan. None of it is reachable from the app.
-- Optional: the app works the same with or without it. Run it once in the
-- Supabase SQL Editor.

begin;

-- Paid plans
drop trigger if exists guard_profile_plan on public.profiles;
drop function if exists public.guard_profile_plan();
alter table public.profiles drop column if exists plan;
drop table if exists public.verified_purchases;

-- Assistant: semantic search
drop function if exists public.match_transactions;
alter table public.transactions drop column if exists embedding;
drop extension if exists vector;

-- Assistant: RPCs and chat history
drop function if exists public.assistant_saldo_mes;
drop function if exists public.assistant_gasto_categoria;
drop function if exists public.assistant_gasto_tag;
drop function if exists public.assistant_top_gastos;
drop function if exists public.assistant_previsao;
drop function if exists public.assistant_compara;
drop function if exists public.assistant_lista_categoria;
drop function if exists public.assistant_maiores_compras;
drop function if exists public.assistant_orcamento;
drop function if exists public.assistant_anomalias;
drop function if exists public.assistant_poupanca;
drop function if exists public.assistant_contas;
drop function if exists public.assistant_metas;
drop function if exists public.assistant_company_saldo_mes;
drop function if exists public.assistant_company_aging;
drop function if exists public.assistant_company_top_gastos;
drop table if exists public.assistant_conversations;

commit;
