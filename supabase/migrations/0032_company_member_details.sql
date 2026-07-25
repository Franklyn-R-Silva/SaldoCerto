-- SaldoCerto — migration 0032
-- Resolve a identidade (e-mail) dos membros de uma empresa. Rode no SQL Editor
-- depois da 0031. `company_members` guarda só user_id; para o quadro de membros
-- mostrar quem é cada um, esta RPC SECURITY DEFINER cruza com auth.users e
-- retorna o e-mail — mas SÓ para membros da mesma empresa (auto-validação).
-- É idempotente.

create or replace function public.company_members_detailed (cid uuid)
  returns table (user_id uuid, role text, email text)
  language plpgsql
  stable
  security definer
  set search_path = public
as $$
begin
  if not public.is_company_member (cid) then
    raise exception 'not authorized' using errcode = '42501';
  end if;
  return query
    select m.user_id, m.role, u.email::text
    from public.company_members m
    join auth.users u on u.id = m.user_id
    where m.company_id = cid
    order by m.created_at asc;
end;
$$;

grant execute on function public.company_members_detailed (uuid) to authenticated;
revoke execute on function public.company_members_detailed (uuid) from anon;
