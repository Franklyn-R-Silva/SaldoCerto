-- SaldoCerto — pgvector: busca semântica de transações (fundação do assistente IA)
-- Rode no SQL Editor do Supabase. Idempotente.
--
-- ⚠️ NÃO aplicar ainda sem decidir o MODELO DE EMBEDDING: a dimensão do vetor
-- (aqui 768) precisa bater com o modelo usado para gerar os embeddings. 768 é a
-- dimensão do `text-embedding-004` do Gemini (free tier). Se trocar de modelo,
-- ajuste `vector(N)` e reindexe.
--
-- Serve a dois recursos: (1) BUSCA_SEMANTICA do assistente "Pergunte ao SaldoCerto"
-- e (2) categorização automática por similaridade. A IA NUNCA lê o banco direto —
-- ela só produz o texto de busca; o embedding e esta função é que tocam os dados,
-- sob RLS. Ver dev-docs/plano-implementacao/02-ASSISTENTE-IA-MSLR.md.

create extension if not exists vector with schema extensions;

-- Embedding da descrição da transação. Preenchido na escrita/import (ou por job de
-- backfill). Nulo até ser gerado; linhas nulas ficam fora do índice e da busca.
alter table public.transactions
  add column if not exists embedding extensions.vector(768);

-- Índice HNSW por cosseno: ideal para busca semântica (read-heavy, baixa latência).
create index if not exists transactions_embedding_idx
  on public.transactions using hnsw (embedding extensions.vector_cosine_ops);

-- Busca as transações mais similares a [query_embedding], SOB RLS: `security
-- invoker` roda com as permissões do chamador, então a policy
-- (auth.uid() = user_id) restringe fisicamente o resultado ao dono — é impossível
-- a IA ver dado de outra conta mesmo sob prompt injection.
create or replace function public.match_transactions(
  query_embedding extensions.vector(768),
  match_count int default 10
)
returns table (id uuid, description text, amount numeric, occurred_on date, similarity float)
language sql
stable
security invoker
set search_path = public, extensions
as $$
  select
    t.id,
    t.description,
    t.amount,
    t.occurred_on,
    1 - (t.embedding <=> query_embedding) as similarity
  from public.transactions t
  where t.embedding is not null          -- RLS já limita a auth.uid() = user_id
  order by t.embedding <=> query_embedding
  limit match_count;
$$;
