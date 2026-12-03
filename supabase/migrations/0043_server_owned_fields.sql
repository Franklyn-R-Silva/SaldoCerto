-- SaldoCerto — migration 0043
-- Run in the Supabase SQL Editor after 0042.
--
-- Fecha três escritas diretas pela API REST que as policies deixavam passar.
-- Todas usam a chave publishable que vai dentro do app, então qualquer usuário
-- logado conseguia fazer isso com um PATCH/POST:
--
--   1) profiles.plan: `update profiles set plan = 'pro'` no próprio perfil
--      liberava o Premium e o Modo Empresa de graça. O Pix é concedido à mão
--      no SQL Editor; a policy "profiles are self-owned" (0018) deixava o dono
--      da linha gravar qualquer coluna, inclusive essa.
--   2) company_transactions: em modo 'hierarchy' o colaborador gravava
--      `approval_status = 'approved'` direto no próprio lançamento (no INSERT ou
--      num UPDATE enquanto 'none'/'draft'/'rejected'). A 0041 diz que só as RPCs
--      mexem nesse campo, mas o `with check` da policy só confere se é membro.
--   3) company_members: a policy de INSERT da 0030 deixava um admin incluir
--      qualquer user_id com qualquer papel, inclusive 'owner' — e a linha de um
--      'owner' ninguém mais edita nem remove (0040). Entrar numa empresa só
--      acontece por `handle_new_company` e `redeem_company_invite`, que são
--      SECURITY DEFINER; o app nunca insere nessa tabela.
--
-- Como os gatilhos decidem quem pode: `current_user` é o papel da requisição.
-- Pelo app (PostgREST) ele é 'authenticated' ou 'anon'. O SQL Editor roda como
-- postgres, as funções SECURITY DEFINER rodam como o dono delas (postgres) e a
-- edge function verify-purchase usa service_role — esses seguem livres. Por
-- isso as funções abaixo são SECURITY INVOKER (o padrão): como definer, o
-- `current_user` seria sempre o dono e a trava não travaria ninguém.
--
-- Os gatilhos não dão erro: o valor enviado pelo cliente é trocado pelo valor
-- antigo (ou pelo padrão, no INSERT). Assim uma escrita legítima que reenvie a
-- linha inteira (fila offline) não quebra, e a tentativa de fraude não muda nada.
--
-- Idempotente.

-- ---------------------------------------------------------------------------
-- 1) profiles.plan só muda pelo servidor
-- ---------------------------------------------------------------------------
create or replace function public.guard_profile_plan()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_user in ('authenticated', 'anon') then
    if tg_op = 'INSERT' then
      new.plan := 'free';
    else
      new.plan := old.plan;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists guard_profile_plan on public.profiles;
create trigger guard_profile_plan
  before insert or update on public.profiles
  for each row execute function public.guard_profile_plan();

-- ---------------------------------------------------------------------------
-- 2) Campos de aprovação só mudam pelas RPCs da 0041
-- ---------------------------------------------------------------------------
create or replace function public.guard_company_tx_approval()
returns trigger
language plpgsql
set search_path = public
as $$
begin
  if current_user in ('authenticated', 'anon') then
    if tg_op = 'INSERT' then
      new.approval_status := 'none';
      new.submitted_at := null;
      new.approved_by := null;
      new.approved_at := null;
      new.rejection_reason := null;
    else
      new.approval_status := old.approval_status;
      new.submitted_at := old.submitted_at;
      new.approved_by := old.approved_by;
      new.approved_at := old.approved_at;
      new.rejection_reason := old.rejection_reason;
    end if;
  end if;
  return new;
end;
$$;

drop trigger if exists guard_company_tx_approval on public.company_transactions;
create trigger guard_company_tx_approval
  before insert or update on public.company_transactions
  for each row execute function public.guard_company_tx_approval();

-- ---------------------------------------------------------------------------
-- 3) Ninguém insere membro direto pela API
-- ---------------------------------------------------------------------------
drop policy if exists "members managed by admins" on public.company_members;
