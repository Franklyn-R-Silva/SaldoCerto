// Supabase Edge Function: ask  —  "Pergunte ao SaldoCerto" (padrão MSLR)
//
// Orquestra o assistente em 3 estágios, de forma que a IA NUNCA erra um número e
// NUNCA toca o banco:
//   [1] ROTEADOR (Gemini, saída JSON) → classifica a intenção + extrai parâmetros.
//   [2] CÁLCULO (RPCs sob RLS)        → funções `assistant_*` fazem a conta exata.
//   [3] PERSONA (Gemini)              → transforma o JSON já calculado em pt-BR.
//
// Usa SOMENTE `GEMINI_API_KEY` (Gemini faz roteador + persona + embedding). O
// cálculo roda com um client autenticado pelo JWT do usuário, então as RPCs
// `security invoker` respeitam a RLS (auth.uid() = user_id).
//
// ⚠️ Privacidade: no tier GRÁTIS do Gemini, os dados enviados (inclusive os
// números do usuário na etapa persona) podem ser usados pelo Google para treino.
// Para produção privada, use Vertex/paid OU troque a persona por templates no
// código (ver dev-docs/plano-implementacao/02-ASSISTENTE-IA-MSLR.md).
//
// Setup: supabase secrets set GEMINI_API_KEY=... ; deploy: supabase functions deploy ask
// Depende das migrations 0022 (pgvector/match_transactions) e 0023 (assistant_*).

import { createClient, SupabaseClient } from 'jsr:@supabase/supabase-js@2';

const MODEL = Deno.env.get('GEMINI_MODEL') ?? 'gemini-2.5-flash-lite';
const EMBED_MODEL = 'text-embedding-004'; // 768 dims — casa com a migration 0022.
const GEMINI = 'https://generativelanguage.googleapis.com/v1beta';

type Intent =
  | 'SALDO_MES'
  | 'GASTO_POR_CATEGORIA'
  | 'GASTO_POR_TAG'
  | 'TOP_GASTOS'
  | 'PREVISAO_FIM_MES'
  | 'BUSCA_SEMANTICA'
  | 'FALLBACK';

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

/** Chama o Gemini generateContent com timeout. `jsonMode` força saída JSON. */
async function generate(
  system: string,
  user: string,
  jsonMode: boolean,
  ms = 15_000,
): Promise<string> {
  const key = Deno.env.get('GEMINI_API_KEY');
  if (!key) throw new Error('GEMINI_API_KEY ausente');
  const ctrl = new AbortController();
  const t = setTimeout(() => ctrl.abort(), ms);
  try {
    const res = await fetch(`${GEMINI}/models/${MODEL}:generateContent?key=${key}`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      signal: ctrl.signal,
      body: JSON.stringify({
        systemInstruction: { parts: [{ text: system }] },
        contents: [{ role: 'user', parts: [{ text: user }] }],
        generationConfig: {
          temperature: jsonMode ? 0 : 0.4,
          ...(jsonMode ? { responseMimeType: 'application/json' } : {}),
        },
      }),
    });
    if (!res.ok) throw new Error(`gemini -> ${res.status}`);
    const data = await res.json();
    return data?.candidates?.[0]?.content?.parts?.[0]?.text ?? '';
  } finally {
    clearTimeout(t);
  }
}

/** Embedding da query (Gemini text-embedding-004, 768 dims). */
async function embed(text: string): Promise<number[]> {
  const key = Deno.env.get('GEMINI_API_KEY');
  if (!key) throw new Error('GEMINI_API_KEY ausente');
  const res = await fetch(`${GEMINI}/models/${EMBED_MODEL}:embedContent?key=${key}`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model: `models/${EMBED_MODEL}`,
      content: { parts: [{ text }] },
    }),
  });
  if (!res.ok) throw new Error(`embed -> ${res.status}`);
  const data = await res.json();
  return data?.embedding?.values ?? [];
}

// [1] Roteador ---------------------------------------------------------------
async function route(
  question: string,
  today: string,
  categories: { id: string; name: string }[],
): Promise<{ intent: Intent; params: Record<string, unknown> }> {
  const system = [
    'Você é um roteador de intenções de um app de finanças pessoais (pt-BR).',
    `Hoje é ${today}. Responda SOMENTE um JSON válido.`,
    'Formato: {"intent": <INTENT>, "params": {...}}.',
    'INTENTs e params:',
    '- SALDO_MES: { "month": "YYYY-MM-01" }',
    '- GASTO_POR_CATEGORIA: { "category_id": <uuid>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- GASTO_POR_TAG: { "tag": <string>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- TOP_GASTOS: { "start": "YYYY-MM-DD", "end": "YYYY-MM-DD", "limit": <int> }',
    '- PREVISAO_FIM_MES: { "month": "YYYY-MM-01" }',
    '- BUSCA_SEMANTICA: { "text": <string> }',
    '- FALLBACK: {}  (quando não entender ou faltar parâmetro)',
    '"end" é EXCLUSIVO. Categorias (id → nome):',
    ...categories.map((c) => `  ${c.id} → ${c.name}`),
    'Para categoria, escolha o id cujo nome mais combina; se nenhum, use FALLBACK.',
  ].join('\n');
  try {
    const parsed = JSON.parse(await generate(system, question, true));
    return { intent: parsed.intent ?? 'FALLBACK', params: parsed.params ?? {} };
  } catch {
    return { intent: 'FALLBACK', params: {} };
  }
}

// [2] Cálculo (RPCs sob RLS) -------------------------------------------------
async function compute(
  supabase: SupabaseClient,
  intent: Intent,
  p: Record<string, any>,
): Promise<unknown> {
  const one = (r: { data: any; error: any }) => {
    if (r.error) throw r.error;
    return Array.isArray(r.data) ? r.data[0] ?? null : r.data;
  };
  const many = (r: { data: any; error: any }) => {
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
      return many(await supabase.rpc('assistant_top_gastos',
        { p_start: p.start, p_end: p.end, p_limit: p.limit ?? 5 }));
    case 'PREVISAO_FIM_MES':
      return one(await supabase.rpc('assistant_previsao', { p_month: p.month }));
    case 'BUSCA_SEMANTICA':
      return many(await supabase.rpc('match_transactions',
        { query_embedding: await embed(String(p.text ?? '')), match_count: 10 }));
    default:
      return null;
  }
}

// [3] Persona ----------------------------------------------------------------
async function personify(question: string, intent: Intent, result: unknown): Promise<string> {
  const system = [
    'Você é o SaldoCerto, um assistente financeiro pessoal amigável (pt-BR).',
    'Responda em 1-3 frases curtas e gentis.',
    'REGRA ABSOLUTA: use EXATAMENTE os números do JSON de dados. NUNCA invente,',
    'arredonde ou altere valores. Formate dinheiro como R$ 1.234,56.',
    'Se os dados forem nulos/vazios, diga que não encontrou e peça para reformular.',
  ].join(' ');
  const text = `Pergunta: ${question}\nIntent: ${intent}\nDados (JSON): ${JSON.stringify(result)}`;
  const out = await generate(system, text, false);
  return out.trim() || 'Desculpe, não consegui responder agora.';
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
    const today = new Date().toISOString().slice(0, 10);

    const { intent, params } = await route(question, today, cats ?? []);
    if (intent === 'FALLBACK') {
      return json({
        intent,
        answer: 'Não entendi. Tente algo como "quanto gastei com mercado esse mês?".',
      });
    }
    const result = await compute(supabase, intent, params);
    const answer = await personify(question, intent, result);
    return json({ intent, data: result, answer });
  } catch (e) {
    console.error('ask error:', e);
    return json({ error: 'internal_error' }, 500);
  }
});
