// Supabase Edge Function: ask  —  "Pergunte ao SaldoCerto" (padrão MSLR)
//
// 3 estágios, de forma que a IA NUNCA erra um número e NUNCA toca o banco:
//   [1] ROTEADOR (Groq)      → classifica a intenção + extrai parâmetros (JSON).
//   [2] CÁLCULO (RPCs, RLS)  → funções `assistant_*` fazem a conta exata.
//   [3] RESPOSTA (template)  → monta o texto pt-BR EM CÓDIGO (sem LLM).
//
// A persona é por TEMPLATE (não usa Gemini): fica grátis, privado (nenhum número
// financeiro sai para uma LLM) e sem depender de cota do Gemini. O Groq só recebe
// a PERGUNTA (não os números) e classifica a intenção. Usa só GROQ_API_KEY.
//
// Setup: supabase secrets set GROQ_API_KEY=... ; deploy: supabase functions deploy ask
// Depende das migrations 0022 (pgvector) e 0023 (assistant_*).

import { createClient, SupabaseClient } from 'jsr:@supabase/supabase-js@2';

const GROQ_MODEL = Deno.env.get('GROQ_MODEL') ?? 'llama-3.1-8b-instant';

type Intent =
  | 'SALDO_MES'
  | 'GASTO_POR_CATEGORIA'
  | 'GASTO_POR_TAG'
  | 'TOP_GASTOS'
  | 'PREVISAO_FIM_MES'
  | 'FALLBACK';

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

const brl = new Intl.NumberFormat('pt-BR', { style: 'currency', currency: 'BRL' });
const money = (v: unknown) => brl.format(Number(v ?? 0));

async function fetchJson(url: string, init: RequestInit, ms = 12_000): Promise<any> {
  const ctrl = new AbortController();
  const t = setTimeout(() => ctrl.abort(), ms);
  try {
    const res = await fetch(url, { ...init, signal: ctrl.signal });
    if (!res.ok) throw new Error(`${url} -> ${res.status}`);
    return await res.json();
  } finally {
    clearTimeout(t);
  }
}

// [1] Roteador (Groq, JSON mode) ---------------------------------------------
async function route(
  question: string,
  today: string,
  categories: { id: string; name: string }[],
): Promise<{ intent: Intent; params: Record<string, any> }> {
  const key = Deno.env.get('GROQ_API_KEY');
  if (!key) throw new Error('GROQ_API_KEY ausente');
  const system = [
    'Você é um roteador de intenções de um app de finanças pessoais (pt-BR).',
    `Hoje é ${today}. Responda SOMENTE um JSON válido, sem texto extra.`,
    'Formato: {"intent": <INTENT>, "params": {...}}.',
    'INTENTs e params:',
    '- SALDO_MES: { "month": "YYYY-MM-01" }',
    '- GASTO_POR_CATEGORIA: { "category_id": <uuid>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- GASTO_POR_TAG: { "tag": <string>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- TOP_GASTOS: { "start": "YYYY-MM-DD", "end": "YYYY-MM-DD", "limit": <int> }',
    '- PREVISAO_FIM_MES: { "month": "YYYY-MM-01" }',
    '- FALLBACK: {}  (quando não entender ou faltar parâmetro)',
    '"end" é EXCLUSIVO. Categorias (id → nome):',
    ...categories.map((c) => `  ${c.id} → ${c.name}`),
    'Para categoria, escolha o id cujo nome mais combina; se nenhum, use FALLBACK.',
  ].join('\n');
  const data = await fetchJson('https://api.groq.com/openai/v1/chat/completions', {
    method: 'POST',
    headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model: GROQ_MODEL,
      temperature: 0,
      response_format: { type: 'json_object' },
      messages: [
        { role: 'system', content: system },
        { role: 'user', content: question },
      ],
    }),
  });
  try {
    const p = JSON.parse(data?.choices?.[0]?.message?.content ?? '{}');
    return { intent: p.intent ?? 'FALLBACK', params: p.params ?? {} };
  } catch {
    return { intent: 'FALLBACK', params: {} };
  }
}

// [2] Cálculo (RPCs sob RLS) -------------------------------------------------
async function compute(
  supabase: SupabaseClient,
  intent: Intent,
  p: Record<string, any>,
): Promise<any> {
  const one = (r: { data: any; error: any }) => {
    if (r.error) throw r.error;
    return Array.isArray(r.data) ? r.data[0] ?? null : r.data;
  };
  const rows = (r: { data: any; error: any }) => {
    if (r.error) throw r.error;
    return r.data ?? [];
  };
  switch (intent) {
    case 'SALDO_MES':
      return one(await supabase.rpc('assistant_saldo_mes', { p_month: p.month }));
    case 'GASTO_POR_CATEGORIA':
      return one(await supabase.rpc('assistant_gasto_categoria',
        { p_category_id: p.category_id, p_start: p.start, p_end: p.end }));
    case 'GASTO_POR_TAG':
      return one(await supabase.rpc('assistant_gasto_tag',
        { p_tag: p.tag, p_start: p.start, p_end: p.end }));
    case 'TOP_GASTOS':
      return rows(await supabase.rpc('assistant_top_gastos',
        { p_start: p.start, p_end: p.end, p_limit: p.limit ?? 5 }));
    case 'PREVISAO_FIM_MES':
      return one(await supabase.rpc('assistant_previsao', { p_month: p.month }));
    default:
      return null;
  }
}

// [3] Resposta por template (sem LLM) ----------------------------------------
function formatAnswer(
  intent: Intent,
  params: Record<string, any>,
  result: any,
  catName: Map<string, string>,
): string {
  switch (intent) {
    case 'SALDO_MES': {
      if (!result) return 'Não encontrei dados de saldo para esse mês.';
      return `Seu saldo neste mês é ${money(result.saldo)} — salário ${money(result.salario)} ` +
        `+ receitas ${money(result.receitas)} − despesas ${money(result.despesas)}.`;
    }
    case 'GASTO_POR_CATEGORIA': {
      const nome = catName.get(params.category_id) ?? 'essa categoria';
      const total = money(result?.total);
      const qtd = Number(result?.qtd ?? 0);
      if (qtd === 0) return `Não achei gastos com ${nome} nesse período.`;
      return `Você gastou ${total} com ${nome} (${qtd} lançamento${qtd > 1 ? 's' : ''}).`;
    }
    case 'GASTO_POR_TAG': {
      const qtd = Number(result?.qtd ?? 0);
      if (qtd === 0) return `Não achei gastos com a etiqueta "${params.tag}" nesse período.`;
      return `Você gastou ${money(result?.total)} com a etiqueta "${params.tag}" ` +
        `(${qtd} lançamento${qtd > 1 ? 's' : ''}).`;
    }
    case 'TOP_GASTOS': {
      const list = (result ?? []) as any[];
      if (!list.length) return 'Não achei gastos nesse período.';
      const linhas = list.map((r, i) =>
        `${i + 1}. ${catName.get(r.category_id) ?? 'Sem categoria'}: ${money(r.total)}`);
      return `Seus maiores gastos:\n${linhas.join('\n')}`;
    }
    case 'PREVISAO_FIM_MES': {
      if (!result) return 'Não encontrei dados para projetar o mês.';
      const proj = money(result.projecao);
      const sal = money(result.salario);
      const estouro = Number(result.projecao ?? 0) > Number(result.salario ?? 0);
      return `No ritmo atual (${money(result.despesas_ate_agora)} em ${result.dias_decorridos} dias), ` +
        `você deve fechar o mês por volta de ${proj}. ` +
        (estouro ? `⚠️ Isso ultrapassa seu salário de ${sal}.`
                 : `Está dentro do seu salário de ${sal}. 👍`);
    }
    default:
      return 'Não entendi. Tente algo como "quanto gastei com mercado esse mês?".';
  }
}

// ---------------------------------------------------------------------------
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

    const { question } = await req.json();
    if (!question || typeof question !== 'string') {
      return json({ error: 'bad_request' }, 400);
    }

    const { data: cats } = await supabase.from('categories').select('id, name');
    const catList = (cats ?? []) as { id: string; name: string }[];
    const catName = new Map(catList.map((c) => [c.id, c.name]));
    const today = new Date().toISOString().slice(0, 10);

    const { intent, params } = await route(question, today, catList);
    if (intent === 'FALLBACK') {
      return json({ intent, answer: formatAnswer('FALLBACK', {}, null, catName) });
    }
    const result = await compute(supabase, intent, params);
    const answer = formatAnswer(intent, params, result, catName);
    return json({ intent, data: result, answer });
  } catch (e) {
    console.error('ask error:', e);
    return json({ error: 'internal_error' }, 500);
  }
});
