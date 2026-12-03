-- SaldoCerto — assistant conversation history in the database (multi-device)
-- Run it in the Supabase SQL Editor (in the SaldoCerto project). Idempotent.
--
-- The app already keeps the history locally (SharedPreferences, offline). This table is
-- the SYNC layer between devices: the client upserts per conversation and,
-- on open, merges with the local copy by `updated_at` (last-write-wins). Online-only:
-- it is not part of the offline mirror (the local copy covers offline). Standard RLS.

create table if not exists public.assistant_conversations (
  id         uuid primary key,               -- id generated on the client (uuid v4)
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
