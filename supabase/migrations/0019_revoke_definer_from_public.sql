-- SaldoCerto — remover funções SECURITY DEFINER da API pública (correção do 0018)
-- Rode no SQL Editor do Supabase. Idempotente, não altera dados.
--
-- Por que a 0018 não bastou: ao criar uma função, o Postgres concede EXECUTE ao
-- papel PUBLIC automaticamente. `anon`/`authenticated` herdam via PUBLIC, então
-- `revoke ... from anon, authenticated` não remove o acesso. É preciso revogar
-- de PUBLIC. (Avisos 0028/0029 do database linter.)

-- Funções de gatilho/manutenção: NUNCA devem ser chamáveis via /rest/v1/rpc.
-- O trigger continua funcionando — triggers não dependem de GRANT ao chamador.
revoke execute on function public.handle_new_user()            from public;
revoke execute on function public.set_transaction_competence() from public;
do $$
begin
  if exists (select 1 from pg_proc where proname = 'rls_auto_enable'
             and pronamespace = 'public'::regnamespace) then
    execute 'revoke execute on function public.rls_auto_enable() from public';
  end if;
end $$;

-- delete_user É chamada pelo app (exclusão de conta), mas não deve ficar aberta
-- ao papel anon nem ao PUBLIC. Revoga de PUBLIC e concede só a authenticated.
-- (A função valida auth.uid() internamente; o aviso 0029 restante é intencional.)
revoke execute on function public.delete_user() from public;
grant  execute on function public.delete_user() to authenticated;
