-- SaldoCerto — migration 0032
-- Resolves the identity (e-mail) of a company's members. Run it in the SQL Editor
-- after 0031. `company_members` only stores user_id; so the member roster can
-- show who each one is, this SECURITY DEFINER RPC joins auth.users and
-- returns the e-mail, but ONLY to members of the same company (self-check).
-- Idempotent.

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
