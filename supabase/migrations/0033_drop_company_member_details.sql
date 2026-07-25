-- SaldoCerto — migration 0033
-- Reverte a 0032: remove a função company_members_detailed (resolução de e-mail
-- dos membros). Rode no SQL Editor depois da 0032 se você já a aplicou e quer
-- desfazê-la. Forward-only: 0032 cria, 0033 remove. É idempotente.
--
-- OBS.: com esta função removida, o app não consegue mais mostrar o e-mail no
-- quadro de membros — o roster volta a exibir só o papel (e "você"). Se você
-- mantiver o PR do roster-por-e-mail, feche-o ou ajuste-o para não depender
-- desta RPC.

drop function if exists public.company_members_detailed (uuid);
