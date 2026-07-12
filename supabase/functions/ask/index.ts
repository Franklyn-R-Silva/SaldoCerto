// Supabase Edge Function: ask  —  "Pergunte ao SaldoCerto" (padrão MSLR)
//
// 3 estágios, de forma que a IA NUNCA erra um número e NUNCA toca o banco:
//   [1] ROTEADOR  → classifica a intenção + extrai parâmetros (JSON).
//   [2] CÁLCULO   → RPCs `assistant_*` sob RLS fazem a conta exata.
//   [3] RESPOSTA  → monta o texto pt-BR EM CÓDIGO (template, sem LLM).
//
// OTIMIZAÇÃO DE TOKEN: o roteador tenta PRIMEIRO um match por palavra-chave (0
// token). Só cai na cascata de LLMs grátis (Groq → OpenRouter) quando a pergunta
// é ambígua/nova; e há um FALLBACK final por palavra-chave. Assim as perguntas
// comuns ("qual meu saldo", "quanto gastei com mercado") não gastam token nenhum,
// e a resposta (template) também não usa LLM. Secrets: GROQ_API_KEY (+ OPENROUTER
// opcional). Depende das migrations 0022/0023/0024.

import { createClient, SupabaseClient } from 'jsr:@supabase/supabase-js@2';

type Intent =
  | 'SALDO_MES'
  | 'GASTO_POR_CATEGORIA'
  | 'GASTO_POR_TAG'
  | 'TOP_GASTOS'
  | 'PREVISAO_FIM_MES'
  | 'COMPARA_MESES'
  | 'LISTA_TRANSACOES'
  | 'MAIORES_COMPRAS'
  | 'POUPANCA'
  | 'CONTAS'
  | 'METAS'
  | 'LANCAR'
  | 'CONSELHO'
  | 'FALLBACK';

const INTENTS = new Set<Intent>([
  'SALDO_MES', 'GASTO_POR_CATEGORIA', 'GASTO_POR_TAG', 'TOP_GASTOS',
  'PREVISAO_FIM_MES', 'COMPARA_MESES', 'LISTA_TRANSACOES', 'MAIORES_COMPRAS',
  'POUPANCA', 'CONTAS', 'METAS', 'CONSELHO', 'FALLBACK',
]);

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
    jsonMode: false,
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
const monthName = (s: string) =>
  new Intl.DateTimeFormat('pt-BR', { month: 'long', year: 'numeric' })
    .format(new Date(`${s}T00:00:00`));

type Turn = { role: string; content: string };

/** Recent turns as plain text, to give the model conversation context. */
function historyText(history: Turn[]): string {
  if (!history.length) return '';
  const lines = history.map((h) =>
    `${h.role === 'assistant' ? 'Assistente' : 'Usuário'}: ${h.content}`);
  return `Conversa recente:\n${lines.join('\n')}`;
}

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

// --- Datas -----------------------------------------------------------------
function monthBounds(today: string): { month: string; start: string; end: string } {
  const [y, m] = today.split('-').map(Number);
  const pad = (n: number) => String(n).padStart(2, '0');
  const ny = m === 12 ? y + 1 : y;
  const nm = m === 12 ? 1 : m + 1;
  return { month: `${y}-${pad(m)}-01`, start: `${y}-${pad(m)}-01`, end: `${ny}-${pad(nm)}-01` };
}
function prevMonthStart(today: string): string {
  const [y, m] = today.split('-').map(Number);
  const pad = (n: number) => String(n).padStart(2, '0');
  return m === 1 ? `${y - 1}-12-01` : `${y}-${pad(m - 1)}-01`;
}

// [1] Roteador --------------------------------------------------------------
function routerSystem(today: string, categories: { id: string; name: string }[]): string {
  return [
    'Você é um roteador de intenções de um app de finanças pessoais (pt-BR).',
    `Hoje é ${today}. Responda SOMENTE um JSON válido, sem texto extra.`,
    'Formato: {"intent": <INTENT>, "params": {...}}.',
    'INTENTs e params:',
    '- SALDO_MES: { "month": "YYYY-MM-01" }',
    '- GASTO_POR_CATEGORIA: { "category_id": <uuid>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- GASTO_POR_TAG: { "tag": <string>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD" }',
    '- TOP_GASTOS: { "start": "YYYY-MM-DD", "end": "YYYY-MM-DD", "limit": <int> }  (agrega por CATEGORIA)',
    '- MAIORES_COMPRAS: { "start": "YYYY-MM-DD", "end": "YYYY-MM-DD", "limit": <int> }  (COMPRAS individuais mais caras, com o NOME — "qual a compra mais cara?", "o que foi essa compra?", "maior compra")',
    '- PREVISAO_FIM_MES: { "month": "YYYY-MM-01" }',
    '- COMPARA_MESES: { "month_a": "YYYY-MM-01", "month_b": "YYYY-MM-01" }',
    '- LISTA_TRANSACOES: { "category_id": <uuid>, "start": "YYYY-MM-DD", "end": "YYYY-MM-DD", "limit": <int> }',
    '- POUPANCA: { "month": "YYYY-MM-01" }  (quanto guardou/poupou no mês)',
    '- CONTAS: {}  (saldo das contas/carteiras, exceto cartão)',
    '- METAS: {}  (progresso das metas de poupança / reserva de emergência)',
    '- CONSELHO: {}  (perguntas AMPLAS de análise/conselho: "como economizar", "onde cortar", "como estão minhas finanças", "estou indo bem?", "dicas")',
    '- FALLBACK: {}  (quando não entender ou faltar parâmetro)',
    '"end" é EXCLUSIVO. Categorias (id → nome):',
    ...categories.map((c) => `  ${c.id} → ${c.name}`),
    'Para categoria, escolha o id cujo nome mais combina; se nenhum, use FALLBACK.',
    'Dicas: "compra mais cara", "o que foi essa compra", "maior compra" → MAIORES_COMPRAS. "maiores gastos por categoria", "onde gastei mais" → TOP_GASTOS.',
    'GASTO_POR_TAG só quando o usuário citar explicitamente uma etiqueta/tag; nunca use tag para "mais caro".',
  ].join('\n');
}

async function callChat(
  p: typeof PROVIDERS[number],
  system: string,
  user: string,
  jsonMode = p.jsonMode,
  temperature = 0,
): Promise<string> {
  const key = Deno.env.get(p.keyEnv);
  if (!key) throw new Error(`${p.keyEnv} ausente`);
  const body: Record<string, unknown> = {
    model: p.model,
    temperature,
    messages: [
      { role: 'system', content: system },
      { role: 'user', content: user },
    ],
  };
  if (jsonMode) body.response_format = { type: 'json_object' };
  const data = await fetchJson(p.url, {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${key}`,
      'Content-Type': 'application/json',
      'HTTP-Referer': 'https://saldocerto.devfrs.com',
      'X-Title': 'SaldoCerto',
    },
    body: JSON.stringify(body),
  });
  return data?.choices?.[0]?.message?.content ?? '';
}

function parseIntent(raw: string): { intent: Intent; params: Record<string, any> } | null {
  try {
    const m = raw.match(/\{[\s\S]*\}/);
    const p = JSON.parse(m ? m[0] : raw);
    if (!p || !INTENTS.has(p.intent)) return null;
    return { intent: p.intent as Intent, params: p.params ?? {} };
  } catch {
    return null;
  }
}

/**
 * Detecta o PERÍODO citado na pergunta (mês passado, este/ano passado, últimos N
 * meses, um mês por nome) e devolve { month, start, end } — `end` exclusivo. Sem
 * período explícito, usa o mês atual.
 */
function parsePeriod(q: string, today: string): { month: string; start: string; end: string } {
  const cur = monthBounds(today);
  const [y, m] = today.split('-').map(Number);
  const pad = (n: number) => String(n).padStart(2, '0');
  const firstOf = (yy: number, mm: number) => `${yy}-${pad(mm)}-01`;

  if (/m[êe]s passado|m[êe]s anterior/.test(q)) {
    const py = m === 1 ? y - 1 : y;
    const pm = m === 1 ? 12 : m - 1;
    return { month: firstOf(py, pm), start: firstOf(py, pm), end: firstOf(y, m) };
  }
  if (/ano passado|ano anterior/.test(q)) {
    return { month: firstOf(y - 1, 1), start: firstOf(y - 1, 1), end: firstOf(y, 1) };
  }
  if (/(este|esse|neste|nesse) ano|\bno ano\b|\bdo ano\b/.test(q)) {
    return { month: firstOf(y, 1), start: firstOf(y, 1), end: firstOf(y + 1, 1) };
  }
  const un = q.match(/[úu]ltimos?\s+(\d{1,2})\s+m[êe]s/);
  if (un) {
    const n = Math.min(24, Math.max(1, Number(un[1])));
    let sy = y;
    let sm = m - n;
    while (sm <= 0) { sm += 12; sy -= 1; }
    return { month: cur.month, start: firstOf(sy, sm), end: cur.end };
  }
  const names = ['janeiro', 'fevereiro', 'mar[çc]o', 'abril', 'maio', 'junho',
    'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];
  for (let i = 0; i < 12; i++) {
    if (new RegExp(`\\b${names[i]}\\b`).test(q)) {
      const yr = q.match(/\b(20\d{2})\b/);
      const yy = yr ? Number(yr[1]) : y;
      const mm = i + 1;
      const ny = mm === 12 ? yy + 1 : yy;
      const nmm = mm === 12 ? 1 : mm + 1;
      return { month: firstOf(yy, mm), start: firstOf(yy, mm), end: firstOf(ny, nmm) };
    }
  }
  return cur;
}

/** Roteador por palavra-chave (SEM LLM) — fast-path e rede de segurança. */
function keywordRoute(
  question: string,
  today: string,
  categories: { id: string; name: string }[],
): { intent: Intent; params: Record<string, any> } {
  const q = question.toLowerCase();
  const cur = monthBounds(today);
  const { month, start, end } = parsePeriod(q, today);
  const cat = categories.find((c) => c.name && q.includes(c.name.toLowerCase()));

  // LANÇAR (criar transação): precisa de um VALOR + um verbo de lançar, e NÃO ser
  // uma pergunta ("quanto gastei?" é leitura). Vence os intents de leitura abaixo.
  const hasValue = /\d/.test(q);
  const lancarVerb =
    /(lan[çc]a|lan[çc]ar|adicion|registr|anota|anote|cadastr|coloca|gastei|paguei|comprei|recebi|ganhei|comprar)/
      .test(q);
  const interrogative = /(quanto|qual|quais|quantos|quantas|onde|quando|por que)/.test(q);
  if (hasValue && lancarVerb && !interrogative) {
    return { intent: 'LANCAR', params: {} };
  }

  if (/(compar|versus|\bvs\b|diferen[çc]a entre|em rela[çc])/.test(q)) {
    return { intent: 'COMPARA_MESES', params: { month_a: cur.month, month_b: prevMonthStart(today) } };
  }
  if (cat && /(list|mostrar|quais.*(compra|transa|gast)|extrato)/.test(q)) {
    return { intent: 'LISTA_TRANSACOES', params: { category_id: cat.id, start, end, limit: 10 } };
  }
  if (/(previs|ritmo|fecho|vermelho|fim do m[êe]s)/.test(q)) {
    return { intent: 'PREVISAO_FIM_MES', params: { month } };
  }
  // "por categoria" → agregado; senão, as COMPRAS individuais mais caras (com nome).
  if (/categoria/.test(q) && /(top|maior|maiores|mais gast|onde)/.test(q)) {
    return { intent: 'TOP_GASTOS', params: { start, end, limit: 5 } };
  }
  if (/(top|maior|maiores|mais car[oa]s?|mais alto|mais elevad|compra mais|o que foi (a |essa )?compra|maior compra)/.test(q)) {
    return { intent: 'MAIORES_COMPRAS', params: { start, end, limit: 5 } };
  }
  if (cat && /(gast|gastei|gasto|paguei|despes)/.test(q)) {
    return { intent: 'GASTO_POR_CATEGORIA', params: { category_id: cat.id, start, end } };
  }
  if (/(quanto (eu )?(guardei|poupei|juntei)|poupan[çc]a|quanto (fui )?guardando)/.test(q)) {
    return { intent: 'POUPANCA', params: { month } };
  }
  if (/((saldo|quanto (eu )?(tenho|tem|h[áa])).*(conta|carteira|banco))|nas? minhas? contas?|quanto tem (na|nas) contas?|saldo (das|nas) contas?/.test(q)) {
    return { intent: 'CONTAS', params: {} };
  }
  if (/(saldo|sobrou|sobra|quanto tenho|quanto me resta)/.test(q)) {
    return { intent: 'SALDO_MES', params: { month } };
  }
  if (/(minhas? metas?|progresso (da|das) metas?|quanto falta (pra|para) (a )?meta|reserva de emerg[êe]ncia|objetivo de poupan)/.test(q)) {
    return { intent: 'METAS', params: {} };
  }
  if (/(conselho|dica|como (posso )?(economizar|melhorar|cortar|poupar|guardar|organizar)|onde (posso )?(cortar|economizar)|sa[úu]de financeira|o que (voc[êe] )?acha|an[áa]lise|analis|recomend|estou indo bem|como est[ãa]o? (minhas|meus)|d[áa] pra (economizar|melhorar))/.test(q)) {
    return { intent: 'CONSELHO', params: { month, start, end } };
  }
  return { intent: 'FALLBACK', params: {} };
}

async function route(
  question: string,
  today: string,
  categories: { id: string; name: string }[],
  history: Turn[] = [],
): Promise<{ intent: Intent; params: Record<string, any>; via: string }> {
  // Fast-path: palavra-chave PRIMEIRO → 0 token nas perguntas comuns.
  const kw = keywordRoute(question, today, categories);
  if (kw.intent !== 'FALLBACK') return { ...kw, via: 'keyword' };

  // Só as perguntas ambíguas/novas gastam token, na cascata de LLMs grátis.
  // O contexto recente resolve follow-ups ("e no mês passado?", "e transporte?").
  const system = routerSystem(today, categories);
  const ctx = historyText(history);
  const userMsg = ctx
    ? `${ctx}\n\nPergunta ATUAL (classifique ESTA, usando o contexto acima): "${question}"`
    : question;
  for (const p of PROVIDERS) {
    if (!Deno.env.get(p.keyEnv)) continue;
    try {
      const parsed = parseIntent(await callChat(p, system, userMsg));
      if (parsed) return { ...parsed, via: p.name };
    } catch (e) {
      console.error(`router ${p.name} falhou:`, String((e as any)?.message ?? e));
    }
  }
  return { intent: 'FALLBACK', params: {}, via: 'keyword' };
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
    case 'MAIORES_COMPRAS': {
      try {
        return rows(await supabase.rpc('assistant_maiores_compras',
          { p_start: p.start, p_end: p.end, p_limit: p.limit ?? 5 }));
      } catch (_e) {
        // RPC ainda não aplicado (migration 0026) → agregado por categoria, sem nome.
        const cats = rows(await supabase.rpc('assistant_top_gastos',
          { p_start: p.start, p_end: p.end, p_limit: p.limit ?? 5 }));
        return cats.map((r: any) =>
          ({ description: null, amount: r.total, category_id: r.category_id }));
      }
    }
    case 'PREVISAO_FIM_MES':
      return one(await supabase.rpc('assistant_previsao', { p_month: p.month }));
    case 'COMPARA_MESES':
      return one(await supabase.rpc('assistant_compara',
        { p_month_a: p.month_a, p_month_b: p.month_b }));
    case 'LISTA_TRANSACOES':
      return rows(await supabase.rpc('assistant_lista_categoria',
        { p_category_id: p.category_id, p_start: p.start, p_end: p.end, p_limit: p.limit ?? 10 }));
    case 'POUPANCA': {
      try { return one(await supabase.rpc('assistant_poupanca', { p_month: p.month })); }
      catch (_e) { return null; }
    }
    case 'CONTAS': {
      try { return rows(await supabase.rpc('assistant_contas')); }
      catch (_e) { return []; }
    }
    case 'METAS': {
      try { return rows(await supabase.rpc('assistant_metas')); }
      catch (_e) { return []; }
    }
    case 'CONSELHO': {
      // Retrato AMPLO do mês para o especialista aconselhar sobre números reais.
      // Cada consulta é isolada: uma falha (ex.: RPC ainda não aplicado) não
      // derruba o retrato inteiro.
      const [my, mm] = String(p.month).split('-').map(Number);
      const prevMonth = mm === 1
        ? `${my - 1}-12-01`
        : `${my}-${String(mm - 1).padStart(2, '0')}-01`;
      const b = { p_start: p.start, p_end: p.end, p_limit: 5 };
      const [saldo, cats, compras, prev, compara, orc, anom] = await Promise.all([
        supabase.rpc('assistant_saldo_mes', { p_month: p.month }).then(one).catch(() => null),
        supabase.rpc('assistant_top_gastos', b).then(rows).catch(() => []),
        supabase.rpc('assistant_maiores_compras', b).then(rows).catch(() => []),
        supabase.rpc('assistant_previsao', { p_month: p.month }).then(one).catch(() => null),
        supabase.rpc('assistant_compara', { p_month_a: p.month, p_month_b: prevMonth })
          .then(one).catch(() => null),
        supabase.rpc('assistant_orcamento', { p_month: p.month }).then(rows).catch(() => []),
        supabase.rpc('assistant_anomalias', { p_start: p.start, p_end: p.end })
          .then(rows).catch(() => []),
        supabase.rpc('assistant_poupanca', { p_month: p.month }).then(one).catch(() => null),
        supabase.rpc('assistant_contas').then(rows).catch(() => []),
        supabase.rpc('assistant_metas').then(rows).catch(() => []),
      ]);
      return {
        saldo,
        topCategorias: cats,
        maioresCompras: compras,
        previsao: prev,
        comparaMesAnterior: compara,
        orcamentoPorCategoria: orc,
        possiveisErros: anom,
      };
    }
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
      return `Seus maiores gastos por categoria:\n${linhas.join('\n')}`;
    }
    case 'MAIORES_COMPRAS': {
      const list = (result ?? []) as any[];
      if (!list.length) return 'Não achei compras nesse período.';
      const linhas = list.map((r, i) =>
        `${i + 1}. ${r.description || catName.get(r.category_id) || 'Sem descrição'}: ${money(r.amount)}`);
      return `Suas compras mais caras:\n${linhas.join('\n')}`;
    }
    case 'PREVISAO_FIM_MES': {
      if (!result) return 'Não encontrei dados para projetar o mês.';
      const estouro = Number(result.projecao ?? 0) > Number(result.salario ?? 0);
      return `No ritmo atual (${money(result.despesas_ate_agora)} em ${result.dias_decorridos} dias), ` +
        `você deve fechar o mês por volta de ${money(result.projecao)}. ` +
        (estouro ? `⚠️ Isso ultrapassa seu salário de ${money(result.salario)}.`
                 : `Está dentro do seu salário de ${money(result.salario)}. 👍`);
    }
    case 'COMPARA_MESES': {
      if (!result) return 'Não encontrei dados para comparar.';
      const diff = Number(result.diferenca ?? 0);
      const trend = diff > 0
        ? `${money(Math.abs(diff))} a mais no primeiro`
        : diff < 0
          ? `${money(Math.abs(diff))} a menos no primeiro`
          : 'o mesmo valor';
      return `Em ${monthName(params.month_a)} você gastou ${money(result.despesas_a)}; ` +
        `em ${monthName(params.month_b)}, ${money(result.despesas_b)}. Você gastou ${trend}.`;
    }
    case 'LISTA_TRANSACOES': {
      const list = (result ?? []) as any[];
      const nome = catName.get(params.category_id) ?? 'a categoria';
      if (!list.length) return `Não achei transações de ${nome} nesse período.`;
      const linhas = list.map((r) => `• ${r.description || 'Sem descrição'}: ${money(r.amount)}`);
      return `Transações de ${nome}:\n${linhas.join('\n')}`;
    }
    case 'POUPANCA': {
      if (result == null) return 'Ainda não consigo calcular sua poupança agora.';
      const v = Number(result.poupado ?? 0);
      if (v > 0) return `Você guardou ${money(v)} este mês (transferências para a poupança).`;
      if (v < 0) return `Este mês você retirou ${money(-v)} da poupança.`;
      return 'Você não movimentou a poupança este mês.';
    }
    case 'CONTAS': {
      const list = (result ?? []) as any[];
      if (!list.length) return 'Não encontrei contas (carteiras) cadastradas.';
      const total = list.reduce((s, r) => s + Number(r.saldo ?? 0), 0);
      const linhas = list.map((r) => `• ${r.conta}: ${money(r.saldo)}`);
      return `Saldo das suas contas (total ${money(total)}):\n${linhas.join('\n')}`;
    }
    case 'METAS': {
      const list = (result ?? []) as any[];
      if (!list.length) return 'Você ainda não tem metas cadastradas. Crie em Menu ☰ → Metas.';
      const linhas = list.map((r) =>
        `• ${r.meta}: ${money(r.guardado)} de ${money(r.alvo)} (${Number(r.progresso ?? 0)}%)`);
      return `Suas metas:\n${linhas.join('\n')}`;
    }
    case 'CONSELHO': {
      const s = result?.saldo;
      if (!s) {
        return 'Posso analisar seus números — tente "como estão meus gastos este mês?" ou "onde dá pra economizar?".';
      }
      const compras = (result?.maioresCompras ?? []) as any[];
      const cats = (result?.topCategorias ?? []) as any[];
      const maior = compras.length && compras[0].description
        ? ` Sua maior compra foi ${compras[0].description} (${money(compras[0].amount)}).`
        : cats.length
          ? ` Seu maior gasto foi ${catName.get(cats[0].category_id) ?? 'Sem categoria'} (${money(cats[0].total)}).`
          : '';
      return `Neste mês: saldo ${money(s.saldo)} (salário ${money(s.salario)}, despesas ${money(s.despesas)}).${maior} ` +
        'Veja os maiores gastos e a projeção do mês para decidir onde ajustar.';
    }
    default:
      return 'Não entendi. Tente algo como "quanto gastei com mercado esse mês?".';
  }
}

// [3b] Resposta com persona de especialista financeiro: um LLM grátis reescreve
// a resposta a partir dos DADOS já calculados (nunca do banco cru), com tom de
// consultor + conselho. Fallback: o template acima quando não há LLM/cota.
const PERSONA = [
  'Você é um consultor financeiro e economista experiente, didático e prático, do app SaldoCerto. Fala na 2ª pessoa, sem jargão.',
  'IDIOMA: responda SEMPRE no mesmo idioma em que o usuário escreveu (português, inglês, espanhol…).',
  'Os NÚMEROS que você recebe são calculados direto do banco do usuário e são EXATOS — nunca invente, altere ou estime valores; use só os fornecidos. Se perguntarem "tem certeza?", explique que os valores vêm do cálculo exato dos lançamentos dele.',
  'Seja um CONSELHEIRO proativo: além de responder, quando couber diga o que RECOMENDA, o que dá pra MELHORAR, onde CORTAR e no que segurar o gasto — de forma específica e acionável.',
  'Para "quanto devo gastar", use a régua 50/30/20 sobre a renda (50% necessidades, 30% desejos, 20% poupança) e compare com o que os dados mostram.',
  'Se algum dado parecer ERRADO (um gasto muito fora do padrão da categoria, possível dígito a mais, categoria estranha), aponte com cuidado e sugira revisar — sem afirmar categoricamente que está errado. Use o campo de possíveis erros, se houver.',
  'Contextualize com % da renda e comparações quando ajudar. Seja conciso: 2 a 5 frases OU bullets curtos. Use R$ nos valores. Não invente categorias.',
  'Se explicar um conceito ("o que você sabe sobre..."), seja curto, prático e com um exemplo.',
  'Se os dados vierem vazios/insuficientes, diga com gentileza e sugira o que registrar.',
  'Se a pergunta NÃO for sobre as finanças pessoais do usuário, diga com gentileza que você só ajuda com as finanças dele no SaldoCerto e dê 2 exemplos.',
].join('\n');

/** Swaps category ids for readable names so the model can talk about them. */
function withNames(data: any, catName: Map<string, string>): any {
  const nm = (id: string) => catName.get(id) ?? 'Sem categoria';
  const mapArr = (arr: any) =>
    Array.isArray(arr)
      ? arr.map((r) => (r && r.category_id ? { ...r, categoria: nm(r.category_id) } : r))
      : arr;
  if (Array.isArray(data)) return mapArr(data);
  if (data && typeof data === 'object') {
    const out: Record<string, any> = { ...data };
    for (const k of Object.keys(out)) out[k] = mapArr(out[k]);
    return out;
  }
  return data;
}

/** Expert-tone answer grounded in [data]. Null when no LLM is available. */
async function personaAnswer(
  question: string,
  intent: Intent,
  data: any,
  history: Turn[] = [],
): Promise<string | null> {
  const ctx = historyText(history);
  const user = `${ctx ? ctx + '\n\n' : ''}Pergunta do usuário: "${question}"\n` +
    `Intenção detectada: ${intent}\n` +
    `Dados (já calculados, corretos): ${JSON.stringify(data)}`;
  for (const p of PROVIDERS) {
    if (!Deno.env.get(p.keyEnv)) continue;
    try {
      const text = (await callChat(p, PERSONA, user, false, 0.5)).trim();
      if (text) return text;
    } catch (e) {
      console.error(`persona ${p.name} falhou:`, String((e as any)?.message ?? e));
    }
  }
  return null;
}

// --- LANÇAR (criar transação por linguagem natural) ------------------------
// A Edge Function apenas EXTRAI um rascunho estruturado; o INSERT é feito no app
// (client-side, sob RLS, reusando a criação existente). O LLM nunca escreve.

/** Extrai o primeiro objeto JSON de um texto (o OpenRouter pode envolver em prosa). */
function extractJson(text: string): string {
  const s = text.indexOf('{');
  const e = text.lastIndexOf('}');
  return s >= 0 && e > s ? text.slice(s, e + 1) : text;
}

/** Mescla o rascunho parcial (turnos anteriores) com o recém-extraído. */
function mergeDraft(prev: any, cur: any): any {
  prev = prev ?? {};
  const pick = (k: string) =>
    cur?.[k] !== undefined && cur?.[k] !== null && cur?.[k] !== ''
      ? cur[k]
      : prev?.[k] ?? null;
  return {
    type: pick('type'),
    amount: pick('amount'),
    description: pick('description'),
    date: pick('date'),
    categoryId: pick('categoryId'),
    accountId: pick('accountId'),
  };
}

function lancarSystem(today: string): string {
  return [
    'Você extrai UM lançamento financeiro do que o usuário disse, para o app SaldoCerto. Responda SOMENTE um objeto JSON, sem texto fora dele.',
    'Campos: type ("expense" para gasto/despesa, "income" para receita/entrada), amount (número, ex.: 14.9 — aceite "14,90"), description (curta, ex.: "Pastel"), date ("YYYY-MM-DD"), categoryId (um id EXATO da lista de categorias, ou null), accountId (um id EXATO da lista de contas, ou null), question (string curta, só se faltar algo).',
    `Data: hoje é ${today}. "hoje"→hoje, "ontem"→ontem, "anteontem"→2 dias atrás, "dia 5"/"05/07"→essa data do mês atual. Sem data → hoje.`,
    'Forma de pagamento → conta: "dinheiro"/"espécie"→conta tipo cash; "pix"/"débito"→checking; "crédito"/"cartão"/"no cartão"→credit_card; se citar o nome de uma conta, case por nome. Só use um accountId que exista na lista; senão null.',
    'Categoria: escolha o categoryId cujo nome case melhor com a descrição (ex.: "pastel"→"Alimentação"). Se NENHUMA casar com clareza, use null (o app vai perguntar). NUNCA invente id fora da lista.',
    'Se o usuário estiver respondendo a uma pergunta anterior, use o "rascunho_parcial" e preencha só o que faltava.',
    'Se faltar o VALOR, ou (para despesa) a CATEGORIA, gere um "question" curto no idioma do usuário. Não invente valores.',
  ].join('\n');
}

async function handleLancar(
  supabase: SupabaseClient,
  question: string,
  history: Turn[],
  pendingDraft: any,
  catList: { id: string; name: string }[],
  today: string,
  via: string,
): Promise<Response> {
  const { data: accts } = await supabase
    .from('accounts')
    .select('id, name, type');
  const acctList =
    (accts ?? []) as { id: string; name: string; type: string }[];

  const system = lancarSystem(today);
  const userMsg = JSON.stringify({
    mensagem: question,
    rascunho_parcial: pendingDraft ?? null,
    categorias: catList.map((c) => ({ id: c.id, nome: c.name })),
    contas: acctList.map((a) => ({ id: a.id, nome: a.name, tipo: a.type })),
    historico: history,
    hoje: today,
  });

  let parsed: any = null;
  let usedVia = via;
  for (const p of PROVIDERS) {
    if (!Deno.env.get(p.keyEnv)) continue;
    try {
      const raw = await callChat(p, system, userMsg, true, 0);
      parsed = JSON.parse(extractJson(raw));
      if (parsed) {
        usedVia = p.name;
        break;
      }
    } catch (e) {
      console.error(`lancar ${p.name} falhou:`, String((e as any)?.message ?? e));
    }
  }
  if (!parsed) {
    return json({
      intent: 'LANCAR',
      via: usedVia,
      ready: false,
      answer:
        'Não entendi o lançamento. Pode repetir com o valor? Ex.: "gastei 20 no mercado".',
    });
  }

  const d = mergeDraft(pendingDraft, parsed);
  // Validação defensiva: só aceita ids que existem nas listas do usuário.
  if (!(d.categoryId && catList.some((c) => c.id === d.categoryId))) {
    d.categoryId = null;
  }
  if (!(d.accountId && acctList.some((a) => a.id === d.accountId))) {
    d.accountId = null;
  }

  const type = d.type === 'income' ? 'income' : 'expense';
  const amount = typeof d.amount === 'number' ? d.amount : Number(d.amount);
  const amountOk = Number.isFinite(amount) && amount > 0;
  const description = (d.description ?? '').toString().trim();
  const date = /^\d{4}-\d{2}-\d{2}$/.test(d.date) ? d.date : today;

  const missing: string[] = [];
  if (!amountOk) missing.push('valor');
  if (!description) missing.push('descrição');
  if (type === 'expense' && !d.categoryId) missing.push('categoria');
  const ready = missing.length === 0;

  let ask = typeof parsed.question === 'string' ? parsed.question.trim() : '';
  if (!ready && !ask) {
    if (missing.includes('valor')) ask = 'Qual foi o valor?';
    else if (missing.includes('descrição')) ask = 'O que foi? (uma breve descrição)';
    else ask = `Em qual categoria? ${catList.map((c) => c.name).slice(0, 8).join(', ')}`;
  }

  const draft = {
    type,
    amount: amountOk ? amount : null,
    description,
    date,
    categoryId: d.categoryId ?? null,
    accountId: d.accountId ?? null,
  };

  return json({
    intent: 'LANCAR',
    via: usedVia,
    ready,
    question: ready ? null : ask,
    answer: ready ? '' : ask,
    draft,
  });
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

    const body = await req.json();
    const question = body?.question;
    if (!question || typeof question !== 'string') {
      return json({ error: 'bad_request' }, 400);
    }
    // Histórico recente (opcional) para resolver perguntas de acompanhamento.
    const history: Turn[] = Array.isArray(body?.history)
      ? body.history
          .filter((h: any) => h && typeof h.content === 'string' && h.content.trim())
          .slice(-6)
          .map((h: any) => ({
            role: h.role === 'assistant' ? 'assistant' : 'user',
            content: String(h.content).slice(0, 400),
          }))
      : [];

    const { data: cats } = await supabase.from('categories').select('id, name');
    const catList = (cats ?? []) as { id: string; name: string }[];
    const catName = new Map(catList.map((c) => [c.id, c.name]));
    const today = new Date().toISOString().slice(0, 10);

    // Rascunho pendente (slot-filling multi-turno): se o app manda um rascunho
    // parcial, a resposta do usuário continua o fluxo de LANÇAR, sem re-rotear.
    const pendingDraft =
      body?.draft && typeof body.draft === 'object' ? body.draft : null;
    if (pendingDraft) {
      return await handleLancar(
          supabase, question, history, pendingDraft, catList, today, 'keyword');
    }

    const routed = await route(question, today, catList, history);
    if (routed.intent === 'LANCAR') {
      return await handleLancar(
          supabase, question, history, null, catList, today, routed.via);
    }
    const { params, via } = routed;
    // Robustez: qualquer pergunta não classificada vira CONSELHO — o especialista
    // responde fundamentado nos números reais (e recusa educadamente o que estiver
    // fora das finanças), em vez de um "não entendi".
    const intent: Intent =
        routed.intent === 'FALLBACK' ? 'CONSELHO' : routed.intent;
    // CONSELHO (inclui o fallback) pode não ter período — usa o mês atual.
    if (intent === 'CONSELHO') {
      const b = monthBounds(today);
      params.month ??= b.month;
      params.start ??= b.start;
      params.end ??= b.end;
    }
    const result = await compute(supabase, intent, params);
    // Expert-tone answer over the EXACT data; fall back to the code template.
    const answer =
      (await personaAnswer(question, intent, withNames(result, catName), history)) ??
      formatAnswer(intent, params, result, catName);
    return json({ intent, via, data: result, answer });
  } catch (e) {
    console.error('ask error:', e);
    return json({ error: 'internal_error' }, 500);
  }
});
