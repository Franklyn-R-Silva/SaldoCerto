// Supabase Edge Function: ask  —  "Pergunte ao SaldoCerto" (padrão MSLR)
//
// 3 estágios, de forma que a IA NUNCA erra um número e NUNCA toca o banco:
//   [1] ROTEADOR  → classifica a intenção + extrai parâmetros (JSON).
//   [2] CÁLCULO   → RPCs `assistant_*` sob RLS fazem a conta exata.
//   [3] RESPOSTA  → monta o texto pt-BR EM CÓDIGO (template, sem LLM).
//
// O roteador é uma CASCATA de provedores GRÁTIS — cai pro próximo quando um
// estoura a cota (429) ou falha, e no fim tem um roteador por palavra-chave em
// código puro (sem LLM). Assim NUNCA é cobrado e NUNCA falha 100%:
//   Groq → OpenRouter (openrouter/free) → keyword.
// A resposta é por template (não usa LLM), então nenhum número sai para uma IA.
//
// Secrets: GROQ_API_KEY (obrigatório p/ o 1º degrau), OPENROUTER_API_KEY (opcional).
// Deploy: supabase functions deploy ask ; depende das migrations 0022/0023.

import { createClient, SupabaseClient } from 'jsr:@supabase/supabase-js@2';

type Intent =
  | 'SALDO_MES'
  | 'GASTO_POR_CATEGORIA'
  | 'GASTO_POR_TAG'
  | 'TOP_GASTOS'
  | 'PREVISAO_FIM_MES'
  | 'FALLBACK';

const INTENTS = new Set<Intent>([
  'SALDO_MES', 'GASTO_POR_CATEGORIA', 'GASTO_POR_TAG',
  'TOP_GASTOS', 'PREVISAO_FIM_MES', 'FALLBACK',
]);

// Cascata de provedores grátis (OpenAI-compatible). Tentados nesta ordem; um
// sem secret é pulado. Ordem: mais rápido/generoso primeiro.
const PROVIDERS = [
  {
    name: 'groq',
    url: 'https://api.groq.com/openai/v1/chat/completions',
    keyEnv: 'GROQ_API_KEY',
    model: Deno.env.get('GROQ_MODEL') ?? 'llama-3.1-8b-instant',
    jsonMode: true,
  },
  {
    name: 'openrouter',
    url: 'https://openrouter.ai/api/v1/chat/completions',
    keyEnv: 'OPENROUTER_API_KEY',
    model: Deno.env.get('OPENROUTER_MODEL') ?? 'openrouter/free',
    jsonMode: false, // modelos :free variados podem não suportar json_object.
  },
];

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

// [1] Roteador — cascata de LLMs grátis + fallback por palavra-chave ---------
function routerSystem(today: string, categories: { id: string; name: string }[]): string {
  return [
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
}

async function callChat(
  p: typeof PROVIDERS[number],
  system: string,
  user: string,
): Promise<string> {
  const key = Deno.env.get(p.keyEnv);
  if (!key) throw new Error(`${p.keyEnv} ausente`);
  const body: Record<string, unknown> = {
    model: p.model,
    temperature: 0,
    messages: [
      { role: 'system', content: system },
      { role: 'user', content: user },
    ],
  };
  if (p.jsonMode) body.response_format = { type: 'json_object' };
  const data = await fetchJson(p.url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${key}`,
      'Content-Type': 'application/json',
      // Cabeçalhos recomendados pelo OpenRouter (ignorados pelos outros).
      'HTTP-Referer': 'https://saldocerto.devfrs.com',
      'X-Title': 'SaldoCerto',
    },
    body: JSON.stringify(body),
  });
  return data?.choices?.[0]?.message?.content ?? '';
}

/** Extrai {intent, params} de um texto que deveria ser JSON (tolerante a lixo). */
function parseIntent(raw: string): { intent: Intent; params: Record<string, any> } | null {
  try {
    const m = raw.match(/\{[\s\S]*\}/); // pega o primeiro bloco {...}
    const p = JSON.parse(m ? m[0] : raw);
    if (!p || !INTENTS.has(p.intent)) return null;
    return { intent: p.intent as Intent, params: p.params ?? {} };
  } catch {
    return null;
  }
}

function monthBounds(today: string): { month: string; start: string; end: string } {
  const [y, m] = today.split('-').map(Number);
  const pad = (n: number) => String(n).padStart(2, '0');
  const ny = m === 12 ? y + 1 : y;
  const nm = m === 12 ? 1 : m + 1;
  return { month: `${y}-${pad(m)}-01`, start: `${y}-${pad(m)}-01`, end: `${ny}-${pad(nm)}-01` };
}

/** Roteador por palavra-chave (SEM LLM) — a rede de segurança que nunca cobra. */
function keywordRoute(
  question: string,
  today: string,
  categories: { id: string; name: string }[],
): { intent: Intent; params: Record<string, any> } {
  const q = question.toLowerCase();
  const { month, start, end } = monthBounds(today);
  if (/(previs|ritmo|fecho|vermelho|fim do m[êe]s)/.test(q)) {
    return { intent: 'PREVISAO_FIM_MES', params: { month } };
  }
  if (/(top|maior|maiores)/.test(q)) {
    return { intent: 'TOP_GASTOS', params: { start, end, limit: 5 } };
  }
  // Categoria citada pelo nome?
  const cat = categories.find((c) => c.name && q.includes(c.name.toLowerCase()));
  if (cat && /(gast|gastei|gasto|paguei|despes)/.test(q)) {
    return { intent: 'GASTO_POR_CATEGORIA', params: { category_id: cat.id, start, end } };
  }
  if (/(saldo|sobrou|sobra|quanto tenho|quanto me resta)/.test(q)) {
    return { intent: 'SALDO_MES', params: { month } };
  }
  return { intent: 'FALLBACK', params: {} };
}

async function route(
  question: string,
  today: string,
  categories: { id: string; name: string }[],
): Promise<{ intent: Intent; params: Record<string, any>; via: string }> {
  const system = routerSystem(today, categories);
  for (const p of PROVIDERS) {
    if (!Deno.env.get(p.keyEnv)) continue; // provedor sem chave → pula
    try {
      const parsed = parseIntent(await callChat(p, system, question));
      if (parsed) return { ...parsed, via: p.name };
    } catch (e) {
      console.error(`router ${p.name} falhou:`, String((e as any)?.message ?? e));
    }
  }
  // Todos os provedores grátis indisponíveis → cai no keyword (custo R$ 0).
  return { ...keywordRoute(question, today, categories), via: 'keyword' };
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
      const qtd = Number(result?.qtd ?? 0);
      if (qtd === 0) return `Não achei gastos com ${nome} nesse período.`;
      return `Você gastou ${money(result?.total)} com ${nome} ` +
        `(${qtd} lançamento${qtd > 1 ? 's' : ''}).`;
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
      const estouro = Number(result.projecao ?? 0) > Number(result.salario ?? 0);
      return `No ritmo atual (${money(result.despesas_ate_agora)} em ${result.dias_decorridos} dias), ` +
        `você deve fechar o mês por volta de ${money(result.projecao)}. ` +
        (estouro ? `⚠️ Isso ultrapassa seu salário de ${money(result.salario)}.`
                 : `Está dentro do seu salário de ${money(result.salario)}. 👍`);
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

    const { intent, params, via } = await route(question, today, catList);
    if (intent === 'FALLBACK') {
      return json({ intent, via, answer: formatAnswer('FALLBACK', {}, null, catName) });
    }
    const result = await compute(supabase, intent, params);
    const answer = formatAnswer(intent, params, result, catName);
    return json({ intent, via, data: result, answer });
  } catch (e) {
    console.error('ask error:', e);
    return json({ error: 'internal_error' }, 500);
  }
});
