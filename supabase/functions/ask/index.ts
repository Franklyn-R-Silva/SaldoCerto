// Supabase Edge Function: ask  —  "Pergunte ao SaldoCerto" (padrão MSLR)
//
// Orquestra o assistente financeiro em 3 estágios, de forma que a IA NUNCA erra
// um número e NUNCA toca o banco:
//   [1] ROTEADOR (Groq)   → classifica a intenção + extrai parâmetros (JSON).
//   [2] CÁLCULO (RPC)     → funções `assistant_*` sob RLS fazem a conta exata.
//   [3] PERSONA (Gemini)  → transforma o JSON já calculado em texto pt-BR.
//
// Segurança: o cálculo roda com um client autenticado pelo JWT do usuário, então
// as RPCs `security invoker` respeitam a RLS (auth.uid() = user_id). As chaves de
// LLM ficam só em secrets. A pergunta do usuário é tratada como NÃO-confiável: o
// roteador só pode emitir intents da lista; parâmetros faltando → FALLBACK.
//
// Setup (uma vez):
//   supabase secrets set GROQ_API_KEY=...
//   supabase secrets set GEMINI_API_KEY=...
//   supabase functions deploy ask
// Depende das migrations 0022 (pgvector/match_transactions) e 0023 (assistant_*).
// SUPABASE_URL / SUPABASE_ANON_KEY são injetadas pela plataforma.

import { createClient, SupabaseClient } from 'jsr:@supabase/supabase-js@2';

const GROQ_MODEL = Deno.env.get('GROQ_MODEL') ?? 'llama-3.1-8b-instant';
const GEMINI_MODEL = Deno.env.get('GEMINI_MODEL') ?? 'gemini-2.5-flash-lite';
const EMBED_MODEL = 'text-embedding-004'; // 768 dims — casa com a migration 0022.

// Intents que o roteador pode emitir. Qualquer outra coisa → FALLBACK.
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

/** Fetch with a hard timeout so one slow upstream can't hang the function. */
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

// ---------------------------------------------------------------------------
// [1] Roteador (Groq, saída JSON forçada)
// ---------------------------------------------------------------------------
async function route(
  question: string,
  today: string,
  categories: { id: string; name: string }[],
): Promise<{ intent: Intent; params: Record<string, unknown> }> {
  const key = Deno.env.get('GROQ_API_KEY');
  if (!key) throw new Error('GROQ_API_KEY ausente');

  const system = [
    'Você é um roteador de intenções de um app de finanças pessoais (pt-BR).',
    `Hoje é ${today}. Responda SOMENTE um JSON válido, sem texto extra.`,
    'Formato: {"intent": <INTENT>, "params": {...}}.',
    'INTENTs válidos e seus params:',
    '- SALDO_MES: { "month": "YYYY-MM-01" }',
    '- GASTO_POR_CATEGORIA: { "category_id": <uuid>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- GASTO_POR_TAG: { "tag": <string>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- TOP_GASTOS: { "start": "YYYY-MM-DD", "end": "YYYY-MM-DD", "limit": <int> }',
    '- PREVISAO_FIM_MES: { "month": "YYYY-MM-01" }',
    '- BUSCA_SEMANTICA: { "text": <string> }',
    '- FALLBACK: {}  (use quando não entender ou faltar parâmetro)',
    '"end" é EXCLUSIVO. Categorias disponíveis (id → nome):',
    ...categories.map((c) => `  ${c.id} → ${c.name}`),
    'Para categoria, escolha o id cujo nome mais combina; se nenhum combinar, use FALLBACK.',
  ].join('\n');

  const body = {
    model: GROQ_MODEL,
    temperature: 0,
    response_format: { type: 'json_object' },
    messages: [
      { role: 'system', content: system },
      { role: 'user', content: question },
    ],
  };
  const data = await fetchJson('https://api.groq.com/openai/v1/chat/completions', {
    method: 'POST',
    headers: { Authorization: `Bearer ${key}`, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  const raw = data?.choices?.[0]?.message?.content ?? '{}';
  try {
    const parsed = JSON.parse(raw);
    return { intent: parsed.intent ?? 'FALLBACK', params: parsed.params ?? {} };
  } catch {
    return { intent: 'FALLBACK', params: {} };
  }
}

// ---------------------------------------------------------------------------
// [2] Cálculo determinístico (RPCs sob RLS). Retorna o JSON imutável.
// ---------------------------------------------------------------------------
async function compute(
  supabase: SupabaseClient,
  intent: Intent,
  p: Record<string, any>,
): Promise<unknown> {
  switch (intent) {
    case 'SALDO_MES':
      return single(await supabase.rpc('assistant_saldo_mes', { p_month: p.month }));
    case 'GASTO_POR_CATEGORIA':
      return single(await supabase.rpc('assistant_gasto_categoria', {
        p_category_id: p.category_id, p_start: p.start, p_end: p.end,
      }));
    case 'GASTO_POR_TAG':
      return single(await supabase.rpc('assistant_gasto_tag', {
        p_tag: p.tag, p_start: p.start, p_end: p.end,
      }));
    case 'TOP_GASTOS':
      return rows(await supabase.rpc('assistant_top_gastos', {
        p_start: p.start, p_end: p.end, p_limit: p.limit ?? 5,
      }));
    case 'PREVISAO_FIM_MES':
      return single(await supabase.rpc('assistant_previsao', { p_month: p.month }));
    case 'BUSCA_SEMANTICA': {
      const embedding = await embed(String(p.text ?? ''));
      return rows(await supabase.rpc('match_transactions', {
        query_embedding: embedding, match_count: 10,
      }));
    }
    default:
      return null;
  }
}

function single(res: { data: any; error: any }): unknown {
  if (res.error) throw res.error;
  return Array.isArray(res.data) ? res.data[0] ?? null : res.data;
}
function rows(res: { data: any; error: any }): unknown {
  if (res.error) throw res.error;
  return res.data ?? [];
}

/** Embedding da query (Gemini text-embedding-004, 768 dims). */
async function embed(text: string): Promise<number[]> {
  const key = Deno.env.get('GEMINI_API_KEY');
  if (!key) throw new Error('GEMINI_API_KEY ausente');
  const url =
    `https://generativelanguage.googleapis.com/v1beta/models/${EMBED_MODEL}:embedContent?key=${key}`;
  const data = await fetchJson(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      model: `models/${EMBED_MODEL}`,
      content: { parts: [{ text }] },
    }),
  });
  return data?.embedding?.values ?? [];
}

// ---------------------------------------------------------------------------
// [3] Persona (Gemini) — só formata o JSON já calculado. NUNCA muda números.
// ---------------------------------------------------------------------------
async function personify(question: string, intent: Intent, result: unknown): Promise<string> {
  const key = Deno.env.get('GEMINI_API_KEY');
  if (!key) throw new Error('GEMINI_API_KEY ausente');

  const system = [
    'Você é o SaldoCerto, um assistente financeiro pessoal amigável (pt-BR).',
    'Responda em 1-3 frases curtas, claras e gentis.',
    'REGRA ABSOLUTA: use EXATAMENTE os números do JSON de dados. NUNCA invente,',
    'arredonde ou altere valores. Formate dinheiro como R$ 1.234,56.',
    'Se os dados forem nulos/vazios, diga que não encontrou e peça para reformular.',
  ].join(' ');

  const url =
    `https://generativelanguage.googleapis.com/v1beta/models/${GEMINI_MODEL}:generateContent?key=${key}`;
  const data = await fetchJson(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      systemInstruction: { parts: [{ text: system }] },
      contents: [{
        role: 'user',
        parts: [{
          text: `Pergunta: ${question}\nIntent: ${intent}\nDados (JSON): ${JSON.stringify(result)}`,
        }],
      }],
      generationConfig: { temperature: 0.4 },
    }),
  });
  return data?.candidates?.[0]?.content?.parts?.[0]?.text?.trim() ??
    'Desculpe, não consegui responder agora.';
}

// ---------------------------------------------------------------------------
Deno.serve(async (req) => {
  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;

    // Client autenticado pelo JWT do usuário → RLS aplicada nas RPCs.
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

    // Categorias do usuário (também sob RLS) para o roteador mapear nome → id.
    const { data: cats } = await supabase.from('categories').select('id, name');
    const today = new Date().toISOString().slice(0, 10);

    // [1] rota → [2] cálculo → [3] persona.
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
    // DEBUG TEMPORÁRIO: devolve o erro real no próprio texto do chat, com status
    // 200, para diagnosticar de dentro do app. REVERTER depois de identificar.
    console.error('ask error:', e);
    return json({ intent: 'DEBUG', answer: 'DEBUG: ' + String((e as any)?.message ?? e) });
  }
});
