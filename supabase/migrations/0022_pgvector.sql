-- SaldoCerto — pgvector: semantic search over transactions (base for the AI assistant)
-- Run it in the Supabase SQL Editor. Idempotent.
--
-- ⚠️ Do NOT apply yet without choosing the EMBEDDING MODEL: the vector dimension
-- (768 here) must match the model used to generate the embeddings. 768 is the
-- dimension of Gemini's `text-embedding-004` (free tier). If you switch models,
-- adjust `vector(N)` and reindex.
--
-- It serves two features: (1) the BUSCA_SEMANTICA intent of the "Ask SaldoCerto"
-- assistant and (2) automatic categorization by similarity. The AI NEVER reads the
-- database directly: it only produces the search text; the embedding and this
-- function are what touch the data, under RLS.

create extension if not exists vector with schema extensions;

-- Embedding of the transaction description. Filled on write/import (or by a
-- backfill job). Null until generated; null rows stay out of the index and the search.
alter table public.transactions
  add column if not exists embedding extensions.vector(768);

-- HNSW cosine index: a good fit for semantic search (read-heavy, low latency).
create index if not exists transactions_embedding_idx
  on public.transactions using hnsw (embedding extensions.vector_cosine_ops);

-- Finds the transactions most similar to [query_embedding], UNDER RLS: `security
-- invoker` runs with the caller's permissions, so the policy
-- (auth.uid() = user_id) physically limits the result to the owner; the AI cannot
-- see another account's data even under prompt injection.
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
  where t.embedding is not null          -- RLS already limits to auth.uid() = user_id
  order by t.embedding <=> query_embedding
  limit match_count;
$$;
