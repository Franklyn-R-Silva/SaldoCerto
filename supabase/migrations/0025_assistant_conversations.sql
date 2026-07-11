-- SaldoCerto — histórico de conversas do assistente no banco (multi-dispositivo)
-- Rode no SQL Editor do Supabase (no projeto SaldoCerto). Idempotente.
--
-- O app já guarda o histórico local (SharedPreferences, offline). Esta tabela é a
-- camada de SINCRONIZAÇÃO entre aparelhos: o cliente faz upsert por conversa e,
-- ao abrir, mescla com o local por `updated_at` (last-write-wins). Online-only —
-- não entra no espelho offline (o local cobre o offline). RLS padrão.

create table if not exists public.assistant_conversations (
  id         uuid primary key,               -- id gerado no cliente (uuid v4)
  user_id    uuid not null references auth.users (id) on delete cascade,
  title      text not null default '',
  messages   jsonb not null default '[]'::jsonb,
  updated_at timestamptz not null default now()
);

create index if not exists assistant_conversations_user_idx
  on public.assistant_conversations (user_id, updated_at desc);

alter table public.assistant_conversations enable row level security;

drop policy if exists "assistant conversations are self-owned"
  on public.assistant_conversations;
create policy "assistant conversations are self-owned"
  on public.assistant_conversations for all
  using (auth.uid() = user_id)
  with check (auth.uid() = user_id);
