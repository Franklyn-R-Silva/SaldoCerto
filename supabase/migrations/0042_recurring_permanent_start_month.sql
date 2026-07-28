-- SaldoCerto — migration 0042
-- Run in the Supabase SQL Editor after 0041.
--
-- Contas fixas PERMANENTES passam a ter mês de vigência.
--
-- Até aqui `start_month` só era preenchido nas contas por período; a permanente
-- ficava com null e `isActiveInMonth` a considerava ativa em QUALQUER mês. Na
-- prática a conta era debitada em meses anteriores à sua própria criação:
-- navegar para janeiro mostrava o aluguel cadastrado em julho. Isso também
-- distorcia o gráfico de 6 meses, a média que dimensiona a reserva de
-- emergência e o cálculo de rollover (inflando o gasto do mês anterior e
-- anulando uma sobra legítima da categoria).
--
-- O backfill usa o mês de `created_at` — a melhor aproximação disponível de
-- "desde quando esta conta existe". O usuário pode corrigir qualquer linha pelo
-- novo campo "Vigente desde" no formulário (útil para uma conta antiga que só
-- foi cadastrada agora).
--
-- Idempotente: só toca linhas que ainda não têm `start_month`.

update public.recurring_bills
set start_month = date_trunc('month', created_at)::date
where start_month is null;
