-- SaldoCerto — migration 0031
-- Convites de empresa por CÓDIGO (sem envio de e-mail). Rode no SQL Editor
-- depois da 0030. Um owner/admin gera um código; outro usuário autenticado o
-- resgata para virar membro. Toda a lógica sensível fica em RPCs SECURITY
-- DEFINER que se auto-validam. É idempotente.

create table
  if not exists public.company_invites (
    id uuid primary key default gen_random_uuid (),
    company_id uuid not null references public.companies (id) on delete cascade,
    code text not null unique,
    role text not null default 'member' check (role in ('admin', 'member')),
    created_by uuid references auth.users (id) on delete set null,
    created_at timestamptz not null default now (),
    expires_at timestamptz not null default now () + interval '7 days',
    redeemed_by uuid references auth.users (id) on delete set null,
    redeemed_at timestamptz
  );

create index if not exists company_invites_company_idx
  on public.company_invites (company_id);

alter table public.company_invites enable row level security;

-- Só owner/admin da empresa enxergam os convites dela (via RPC não é preciso,
-- mas permite listar pendentes no futuro).
drop policy if exists "invites readable by admins" on public.company_invites;
create policy "invites readable by admins" on public.company_invites for select
  using (public.has_company_role (company_id, array['owner', 'admin']));

-- ---------------------------------------------------------------------------
-- RPC: gerar convite (owner/admin) → retorna o código
-- ---------------------------------------------------------------------------
create or replace function public.create_company_invite (cid uuid, invite_role text)
  returns text
  language plpgsql
  security definer
  set search_path = public
as $$
declare
  new_code text;
begin
  if not public.has_company_role (cid, array['owner', 'admin']) then
    raise exception 'not authorized' using errcode = '42501';
  end if;
  if invite_role not in ('admin', 'member') then
    invite_role := 'member';
  end if;
  new_code := upper(substr(replace(gen_random_uuid()::text, '-', ''), 1, 8));
  insert into public.company_invites (company_id, code, role, created_by)
  values (cid, new_code, invite_role, (select auth.uid()));
  return new_code;
end;
$$;

-- ---------------------------------------------------------------------------
-- RPC: resgatar convite → vira membro; retorna a company_id
-- ---------------------------------------------------------------------------
create or replace function public.redeem_company_invite (invite_code text)
  returns uuid
  language plpgsql
  security definer
  set search_path = public
as $$
declare
  inv public.company_invites%rowtype;
  uid uuid := (select auth.uid());
begin
  if uid is null then
    raise exception 'not authenticated' using errcode = '42501';
  end if;
  select * into inv from public.company_invites
    where code = upper(trim(invite_code))
      and redeemed_at is null
      and expires_at > now ()
    limit 1;
  if not found then
    raise exception 'invalid or expired invite' using errcode = 'P0002';
  end if;
  insert into public.company_members (company_id, user_id, role)
  values (inv.company_id, uid, inv.role)
  on conflict (company_id, user_id) do nothing;
  update public.company_invites
    set redeemed_by = uid, redeemed_at = now ()
    where id = inv.id;
  return inv.company_id;
end;
$$;

-- ---------------------------------------------------------------------------
-- RPC: sair da empresa (qualquer membro, menos o dono)
-- ---------------------------------------------------------------------------
create or replace function public.leave_company (cid uuid)
  returns void
  language plpgsql
  security definer
  set search_path = public
as $$
declare
  uid uuid := (select auth.uid());
begin
  if public.has_company_role (cid, array['owner']) then
    raise exception 'owner cannot leave' using errcode = '42501';
  end if;
  delete from public.company_members where company_id = cid and user_id = uid;
end;
$$;

-- Estas RPCs SÃO chamadas pelo app (diferente das funções de gatilho da 0030).
grant execute on function public.create_company_invite (uuid, text) to authenticated;
grant execute on function public.redeem_company_invite (text) to authenticated;
grant execute on function public.leave_company (uuid) to authenticated;
revoke execute on function public.create_company_invite (uuid, text) from anon;
revoke execute on function public.redeem_company_invite (text) from anon;
revoke execute on function public.leave_company (uuid) from anon;
