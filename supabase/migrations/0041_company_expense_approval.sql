-- SaldoCerto — migration 0041
-- Fluxo de aprovação de despesas. Rode no SQL Editor depois da 0040.
--
-- POR QUE UMA COLUNA NOVA, e não reaproveitar `status`:
--   `status` (settled|pending) responde "o dinheiro já saiu?" e alimenta o
--   fluxo de caixa, o calendário e o DRE. Aprovação responde "posso gastar?".
--   São eixos independentes — uma despesa pode estar aprovada e ainda não paga.
--   Sobrecarregar `status` quebraria os relatórios que já existem.
--
-- POR QUE RPC, e não policy de UPDATE:
--   "só o gestor DESTE colaborador, e só até a alçada dele" não se expressa bem
--   num `with check`. E deixar `approval_status` gravável pelo cliente significa
--   que qualquer um se auto-aprova com um PATCH. As transições só acontecem por
--   estas funções, que são SECURITY DEFINER e conferem a permissão por dentro.
--
-- Idempotente.

-- ---------------------------------------------------------------------------
-- 1) Colunas de aprovação
-- ---------------------------------------------------------------------------
-- Default 'none': todo lançamento já existente, e todo lançamento de empresa em
-- modo 'flat', fica fora do fluxo. Nada muda para quem não optou pela hierarquia.
alter table public.company_transactions
  add column if not exists approval_status text not null default 'none',
  add column if not exists submitted_at timestamptz,
  add column if not exists approved_by uuid references auth.users (id) on delete set null,
  add column if not exists approved_at timestamptz,
  add column if not exists rejection_reason text;

do $$
begin
  if not exists (
    select 1 from pg_constraint
    where conname = 'company_transactions_approval_status_check'
  ) then
    alter table public.company_transactions
      add constraint company_transactions_approval_status_check check (
        approval_status in (
          'none', 'draft', 'submitted', 'approved', 'rejected', 'paid'
        )
      );
  end if;
end $$;

-- A fila de aprovação é o acesso mais quente da tela do gestor. Índice parcial:
-- a esmagadora maioria das linhas é 'none' e não interessa aqui.
create index if not exists company_transactions_approval_idx
  on public.company_transactions (company_id, approval_status)
  where approval_status <> 'none';

-- ---------------------------------------------------------------------------
-- 2) Trilha de auditoria (append-only)
-- ---------------------------------------------------------------------------
create table
  if not exists public.company_expense_events (
    id uuid primary key default gen_random_uuid (),
    expense_id uuid not null references public.company_transactions (id) on delete cascade,
    company_id uuid not null references public.companies (id) on delete cascade,
    actor_id uuid references auth.users (id) on delete set null,
    action text not null check (
      action in ('submitted', 'approved', 'rejected', 'paid', 'reopened')
    ),
    note text,
    created_at timestamptz not null default now ()
  );

create index if not exists company_expense_events_expense_idx
  on public.company_expense_events (expense_id, created_at);

-- ---------------------------------------------------------------------------
-- 3) Quem pode aprovar UM lançamento
-- ---------------------------------------------------------------------------
create or replace function public.can_approve_company_tx (p_tx uuid)
  returns boolean
  language plpgsql
  stable
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_author uuid;
  v_amount numeric;
  v_cc     uuid;
  v_role   text;
  v_limit  numeric;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.created_by, t.amount, t.cost_center_id
    into v_cid, v_author, v_amount, v_cc
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null then
    return false;
  end if;

  v_role := public.company_role_of (v_cid);
  if v_role is null then
    return false;
  end if;

  -- owner/admin aprovam qualquer coisa, inclusive o próprio lançamento: são o
  -- topo da cadeia, e travá-los criaria um beco sem saída numa empresa de uma
  -- pessoa só. A auto-aprovação fica registrada em company_expense_events.
  if v_role in ('owner', 'admin') then
    return true;
  end if;

  -- Do gestor para baixo, ninguém aprova a própria despesa.
  if v_author = v_me then
    return false;
  end if;

  -- Alçada: acima do limite, sobe para owner/admin.
  select m.approval_limit into v_limit
  from public.company_members m
  where m.company_id = v_cid and m.user_id = v_me;

  if v_limit is not null and v_amount > v_limit then
    return false;
  end if;

  if v_role = 'financeiro' then
    return true;
  end if;

  if v_role = 'gestor' then
    return exists (
      -- quem se reporta a mim
      select 1 from public.company_members m
      where m.company_id = v_cid
        and m.user_id = v_author
        and m.manager_id = v_me
    ) or (
      -- ou despesa alocada no meu centro de custo
      v_cc is not null and exists (
        select 1 from public.company_members m
        where m.company_id = v_cid
          and m.user_id = v_me
          and m.cost_center_id = v_cc
      )
    );
  end if;

  return false;
end;
$$;

-- ---------------------------------------------------------------------------
-- 4) Transições de estado
-- ---------------------------------------------------------------------------
-- Colaborador envia a própria despesa para aprovação. 'rejected' volta para a
-- fila (corrigiu e reenviou), por isso está entre os estados de origem.
create or replace function public.company_expense_submit (p_tx uuid)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_author uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.created_by, t.approval_status
    into v_cid, v_author, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if v_author is distinct from v_me then
    raise exception 'not_the_author' using errcode = 'insufficient_privilege';
  end if;

  if v_status not in ('none', 'draft', 'rejected') then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  update public.company_transactions
  set approval_status = 'submitted',
      submitted_at = now (),
      -- limpa a recusa anterior para não confundir na segunda rodada
      rejection_reason = null
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action)
  values (p_tx, v_cid, v_me, 'submitted');
end;
$$;

create or replace function public.company_expense_approve (
  p_tx uuid,
  p_note text default null
)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.approval_status
    into v_cid, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if v_status <> 'submitted' then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  if not public.can_approve_company_tx (p_tx) then
    raise exception 'not_allowed_to_approve' using errcode = 'insufficient_privilege';
  end if;

  update public.company_transactions
  set approval_status = 'approved',
      approved_by = v_me,
      approved_at = now ()
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action, note)
  values (p_tx, v_cid, v_me, 'approved', p_note);
end;
$$;

-- A recusa EXIGE motivo: sem ele o colaborador não sabe o que corrigir.
create or replace function public.company_expense_reject (
  p_tx uuid,
  p_reason text
)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  if p_reason is null or btrim(p_reason) = '' then
    raise exception 'reason_required' using errcode = 'check_violation';
  end if;

  select t.company_id, t.approval_status
    into v_cid, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if v_status <> 'submitted' then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  if not public.can_approve_company_tx (p_tx) then
    raise exception 'not_allowed_to_approve' using errcode = 'insufficient_privilege';
  end if;

  update public.company_transactions
  set approval_status = 'rejected',
      rejection_reason = btrim(p_reason),
      approved_by = null,
      approved_at = null
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action, note)
  values (p_tx, v_cid, v_me, 'rejected', btrim(p_reason));
end;
$$;

-- O financeiro fecha o ciclo: marca como paga E baixa no razão (`status`), que
-- é o que o DRE e o fluxo de caixa leem. É aqui que os dois eixos se encontram.
create or replace function public.company_expense_mark_paid (p_tx uuid)
  returns void
  language plpgsql
  volatile
  security definer
  set search_path = public
as $$
declare
  v_cid    uuid;
  v_status text;
  v_me     uuid := (select auth.uid());
begin
  select t.company_id, t.approval_status
    into v_cid, v_status
  from public.company_transactions t
  where t.id = p_tx;

  if v_cid is null or not public.is_company_member (v_cid) then
    raise exception 'expense_not_found' using errcode = 'no_data_found';
  end if;

  if not public.has_company_role (v_cid, array['owner', 'admin', 'financeiro']) then
    raise exception 'not_allowed_to_pay' using errcode = 'insufficient_privilege';
  end if;

  if v_status <> 'approved' then
    raise exception 'invalid_transition' using errcode = 'check_violation';
  end if;

  update public.company_transactions
  set approval_status = 'paid',
      status = 'settled'
  where id = p_tx;

  insert into public.company_expense_events (expense_id, company_id, actor_id, action)
  values (p_tx, v_cid, v_me, 'paid');
end;
$$;

-- ---------------------------------------------------------------------------
-- 5) A fila do aprovador
-- ---------------------------------------------------------------------------
-- `security invoker` de propósito: a RLS de company_transactions continua
-- valendo, e a função só acrescenta o filtro de "posso aprovar isto". Mantém a
-- regra de alçada num lugar só, em vez de reimplementá-la no cliente.
create or replace function public.company_expenses_to_approve (p_cid uuid)
  returns setof public.company_transactions
  language sql
  stable
  security invoker
  set search_path = public
as $$
  select t.*
  from public.company_transactions t
  where t.company_id = p_cid
    and t.approval_status = 'submitted'
    and public.can_approve_company_tx (t.id)
  order by t.submitted_at asc;
$$;

-- ---------------------------------------------------------------------------
-- 6) RLS
-- ---------------------------------------------------------------------------
alter table public.company_expense_events enable row level security;

-- Só leitura, e apenas dos eventos de lançamentos que o usuário já enxerga: a
-- subconsulta roda sob a RLS de company_transactions, então a regra de
-- visibilidade da 0040 é herdada de graça. SEM policy de insert/update/delete —
-- a trilha só é escrita pelas funções acima, que são SECURITY DEFINER.
drop policy if exists "expense events readable" on public.company_expense_events;
create policy "expense events readable" on public.company_expense_events for select
  using (
    exists (
      select 1 from public.company_transactions t
      where t.id = expense_id
    )
  );

-- Trava a edição de um lançamento que já entrou no fluxo: depois de enviado,
-- só owner/admin/financeiro mexem. Sem isso o colaborador lançaria R$ 50, seria
-- aprovado, e depois trocaria o valor para R$ 5.000.
drop policy if exists "company tx update" on public.company_transactions;
create policy "company tx update" on public.company_transactions for update
  using (
    public.can_see_company_tx (company_id, created_by, cost_center_id)
    and (
      public.company_access_mode (company_id) = 'flat'
      or public.company_role_of (company_id) in ('owner', 'admin', 'financeiro')
      or approval_status in ('none', 'draft', 'rejected')
    )
  )
  with check (public.is_company_member (company_id));
