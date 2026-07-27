// Supabase Edge Function: ask-company  —  "Assistente da empresa"
//
// Mesma filosofia do `ask` (MSLR), porém sobre os dados de UMA empresa e de forma
// TOTALMENTE determinística: um roteador por palavra-chave (0 token, sem LLM)
// classifica a pergunta numa intenção, os RPCs `assistant_company_*` (migration
// 0038) fazem a conta exata sob a RLS de empresa, e a resposta pt-BR é montada em
// template. Nada de LLM → nada de número errado e nenhum segredo necessário.
//
// Body: { companyId: string, question: string, month?: 'YYYY-MM-DD' }
// Resposta: { answer: string, intent: string, via: 'keyword' }

import { createClient } from 'jsr:@supabase/supabase-js@2';

type Intent =
  | 'SALDO_MES'
  | 'A_PAGAR'
  | 'A_RECEBER'
  | 'TOP_GASTOS'
  | 'FATURAMENTO'
  | 'AJUDA';

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

const brl = (n: number) =>
  new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' })
    .format(Number(n) || 0);

/// Normaliza para casar palavra-chave sem depender de acento/caixa.
function norm(s: string): string {
  return s
    .toLowerCase()
    .normalize('NFD')
    .replace(/[̀-ͯ]/g, '');
}

/// Roteia por palavra-chave, na ordem de prioridade das perguntas mais comuns.
function route(question: string): Intent {
  const q = norm(question);
  const has = (...ks: string[]) => ks.some((k) => q.includes(k));

  if (has('a receber', 'receber', 'me devem', 'vao me pagar')) return 'A_RECEBER';
  if (has('a pagar', 'pagar', 'contas', 'devo', 'vencid', 'boleto')) {
    return 'A_PAGAR';
  }
  if (has('maior', 'onde gast', 'gasto', 'gastei', 'despesa', 'categoria')) {
    return 'TOP_GASTOS';
  }
  if (has('faturamento', 'faturei', 'receita', 'vendi', 'entrou', 'imposto')) {
    return 'FATURAMENTO';
  }
  if (has('saldo', 'resultado', 'lucro', 'sobrou', 'como estou', 'como esta')) {
    return 'SALDO_MES';
  }
  return 'AJUDA';
}

const HELP = [
  'Posso responder sobre a empresa. Tente perguntar:',
  '• "Qual o resultado do mês?"',
  '• "Quanto tenho a pagar?"',
  '• "Quanto tenho a receber?"',
  '• "Quais meus maiores gastos?"',
  '• "Qual meu faturamento do mês?"',
].join('\n');

// deno-lint-ignore no-explicit-any
function first(rows: any): any {
  return Array.isArray(rows) ? (rows[0] ?? {}) : (rows ?? {});
}

Deno.serve(async (req) => {
  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const authHeader = req.headers.get('Authorization') ?? '';
    const supabase = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return json({ error: 'unauthorized' }, 401);

    const body = await req.json().catch(() => null);
    const companyId = body?.companyId;
    const question = body?.question;
    if (!companyId || typeof companyId !== 'string') {
      return json({ error: 'bad_request', detail: 'companyId' }, 400);
    }
    if (!question || typeof question !== 'string') {
      return json({ error: 'bad_request', detail: 'question' }, 400);
    }

    // Mês-alvo: o app manda o mês selecionado; senão usa o mês atual.
    const month = (typeof body?.month === 'string' && body.month)
      ? body.month
      : new Date().toISOString().slice(0, 10);

    const intent = route(question);
    let answer = HELP;

    switch (intent) {
      case 'SALDO_MES': {
        const { data, error } = await supabase.rpc('assistant_company_saldo_mes', {
          p_cid: companyId,
          p_month: month,
        });
        if (error) throw error;
        const r = first(data);
        answer =
          `No mês, a empresa teve ${brl(r.receitas)} de receitas e ` +
          `${brl(r.despesas)} de despesas. Resultado: ${brl(r.resultado)}.`;
        break;
      }
      case 'FATURAMENTO': {
        const { data, error } = await supabase.rpc('assistant_company_saldo_mes', {
          p_cid: companyId,
          p_month: month,
        });
        if (error) throw error;
        const r = first(data);
        answer = `O faturamento (receitas realizadas) do mês foi ${brl(r.receitas)}.`;
        break;
      }
      case 'A_PAGAR': {
        const { data, error } = await supabase.rpc('assistant_company_aging', {
          p_cid: companyId,
        });
        if (error) throw error;
        const r = first(data);
        const venc = Number(r.vencidas) > 0
          ? ` Desse total, ${brl(r.vencidas)} já está vencido.`
          : '';
        answer = `Contas a pagar em aberto: ${brl(r.a_pagar)}.${venc}`;
        break;
      }
      case 'A_RECEBER': {
        const { data, error } = await supabase.rpc('assistant_company_aging', {
          p_cid: companyId,
        });
        if (error) throw error;
        const r = first(data);
        answer = `Valores a receber em aberto: ${brl(r.a_receber)}.`;
        break;
      }
      case 'TOP_GASTOS': {
        const { data, error } = await supabase.rpc(
          'assistant_company_top_gastos',
          { p_cid: companyId, p_month: month, p_limit: 5 },
        );
        if (error) throw error;
        const rows = (Array.isArray(data) ? data : []) as {
          categoria: string;
          total: number;
        }[];
        if (rows.length === 0) {
          answer = 'Não há despesas realizadas neste mês.';
        } else {
          const lines = rows
            .map((r, i) => `${i + 1}. ${r.categoria}: ${brl(r.total)}`)
            .join('\n');
          answer = `Seus maiores gastos do mês:\n${lines}`;
        }
        break;
      }
      case 'AJUDA':
        answer = HELP;
        break;
    }

    return json({ answer, intent, via: 'keyword' });
  } catch (e) {
    return json({ error: 'internal', detail: String(e) }, 500);
  }
});
