-- SaldoCerto — origem da transação (preparação p/ ingestão automática)
-- Rode no SQL Editor do Supabase. Idempotente.
--
-- Motivo: hoje toda transação é digitada à mão. Para não fechar a porta a
-- ingestões automáticas (import OFX/CSV, leitura de notificação e, no futuro,
-- Open Finance via agregador) sem retrabalho de schema, cada linha passa a
-- registrar:
--   * source       — de onde veio (padrão 'manual'; linhas antigas viram 'manual').
--   * external_id  — id da transação no provedor (ou hash do comprovante/OFX),
--                    usado para DEDUP: reimportar/ressincronizar não duplica.
--   * synced_at    — quando foi puxada/sincronizada do provedor (null p/ manual).
--
-- Nenhuma integração é ligada aqui: é só o "não fechar a porta". Continua tudo
-- protegido pela policy existente (auth.uid() = user_id) — nada de RLS novo.

alter table public.transactions
  add column if not exists source text not null default 'manual'
    check (source in ('manual', 'import', 'notification', 'open_finance'));

alter table public.transactions
  add column if not exists external_id text;

alter table public.transactions
  add column if not exists synced_at timestamptz;

-- Dedup só para linhas com origem externa: uma transação do provedor (mesmo
-- user + source + external_id) não pode entrar duas vezes. Linhas manuais têm
-- external_id nulo e ficam de fora do índice (nulos não colidem), então não há
-- restrição para quem digita à mão.
create unique index if not exists transactions_source_external_idx
  on public.transactions (user_id, source, external_id)
  where external_id is not null;
