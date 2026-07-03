-- Free-form tags/labels on transactions (first array column in the schema).
-- Applied manually in the Supabase SQL Editor, like the previous migrations.
alter table public.transactions
  add column if not exists tags text[] not null default '{}';

-- GIN index so tag filtering (array-contains / overlaps) stays fast as the
-- table grows. Filtering is currently client-side, but this keeps the door
-- open for a server-side `.contains('tags', [...])` without a schema change.
create index if not exists transactions_tags_idx
  on public.transactions using gin (tags);
