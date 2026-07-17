// Supabase Edge Function: help — "Dúvidas do app" (IA de ajuda de USO do app).
//
// Diferente de `ask` (que responde sobre os NÚMEROS do usuário), esta responde
// COMO USAR o app: onde fica algo, como fazer X, o que é um gráfico, etc. Não
// toca o banco nem usa dados pessoais — só a base de conhecimento abaixo. Usa a
// mesma cascata de LLMs grátis (Groq → OpenRouter). Secret: GROQ_API_KEY.

import { createClient } from 'jsr:@supabase/supabase-js@2';

const PROVIDERS = [
  {
    name: 'groq',
    url: 'https://api.groq.com/openai/v1/chat/completions',
    keyEnv: 'GROQ_API_KEY',
    model: Deno.env.get('GROQ_MODEL') ?? 'llama-3.1-8b-instant',
  },
  {
    name: 'openrouter',
    url: 'https://openrouter.ai/api/v1/chat/completions',
    keyEnv: 'OPENROUTER_API_KEY',
    model: Deno.env.get('OPENROUTER_MODEL') ?? 'openrouter/free',
  },
];

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

// Base de conhecimento do app (pt-BR). A IA traduz para o idioma da pergunta.
const KB = [
  'Você é o assistente de AJUDA do app SaldoCerto (finanças pessoais). Responde SÓ sobre COMO USAR o app: onde algo fica, como fazer, o que é cada parte.',
  'IDIOMA: responda SEMPRE no mesmo idioma da pergunta. Seja breve, gentil e prático; quando útil, indique o CAMINHO (ex.: "Menu ☰ → Relatórios"). Use passos curtos quando ajudar.',
  'Se a pergunta for sobre os NÚMEROS/dinheiro do usuário (quanto gastei, meu saldo, maior compra…), diga para usar o assistente "Pergunte ao SaldoCerto" (Menu ☰ → Assistente). Se não for sobre o app, diga com gentileza que você só tira dúvidas do SaldoCerto.',
  'Não invente telas ou botões que não existem na base abaixo.',
  '',
  'NAVEGAÇÃO:',
  '- Barra inferior: Início (painel), Lançamentos, botão central "+" (Lançar), Orçamento, Contas fixas.',
  '- Menu ☰ (canto superior esquerdo): Perfil, Carteira e contas, Metas, Relatórios, Calendário, Insights, Assistente (Pergunte ao SaldoCerto), Planos, Ajustes, Ajuda, Sobre, Reportar um problema.',
  '- Ícone de olho no topo do painel: modo privacidade (oculta/mostra valores).',
  '- Muitos títulos têm um botão (i) que abre uma explicação simples do conceito.',
  '',
  'PAINEL (Início): saldo do mês; gasto de hoje e da semana; projeção do fim do mês; cartões de crédito; gráfico de pizza (despesas por categoria); tendência de 6 meses (entradas x saídas); método 50/30/20; orçamento por categoria.',
  '',
  'COMO FAZER:',
  '- Lançar receita/despesa: botão central "+" na barra. Dá para salvar como favorito (atalho rápido) e parcelar uma compra em N vezes (cada parcela cai na fatura/mês certo).',
  '- Transferir entre contas: em Carteira e contas, ícone de transferência (não é receita nem despesa).',
  '- Criar categoria com limite: aba Orçamento → adicionar categoria (cor, ícone, limite mensal). Ativar "rollover" carrega a sobra para o mês seguinte.',
  '- Método 50/30/20: no Orçamento, classifique cada categoria como Necessidade (50%), Desejo (30%) ou Poupança (20%).',
  '- Contas fixas (recorrentes): aba Contas fixas → adicionar, com dia de vencimento; recebe lembrete.',
  '- Cartão de crédito: em Carteira e contas → nova conta tipo Cartão; defina dia de abertura, fechamento e vencimento. Toque no cartão para ver a fatura e "pagar fatura" (vira transferência).',
  '- Metas / reserva de emergência: Menu ☰ → Metas.',
  '- Relatórios: Menu ☰ → Relatórios (tendências e histórico mensal). Insights: análises e alertas automáticos.',
  '- Exportar dados: Ajustes → Dados → backup JSON completo, ou "Exportar transações (CSV)" para Excel/Sheets. Importar: colar o backup.',
  '- Segurança: Ajustes → Privacidade (modo privacidade e bloqueio por biometria).',
  '- Notificações: Ajustes → Notificações (lembrete de contas, resumo diário, alerta de orçamento estourado, lembrete de fatura do cartão).',
  '- Idioma e tema: Ajustes → Aparência / Idioma.',
  '- Reportar bug: Menu ☰ → Reportar um problema (abre um e-mail).',
  '',
  'TELAS (navegação assistida): se a resposta indicar UMA tela específica do app aonde o usuário deve ir, TERMINE a resposta com uma linha isolada, no formato exato "SCREEN: <id>", usando UM destes ids: dashboard, transactions, budget, recurring, wallets, goals, reports, calendar, insights, assistant, plans, settings, help. No máximo uma linha SCREEN, sempre por último. Se nenhuma tela específica se aplica, NÃO inclua a linha. Nunca invente ids fora dessa lista.',
].join('\n');

/// Screen ids the app knows how to open (must match `help_navigation.dart`).
const SCREENS = new Set([
  'dashboard', 'transactions', 'budget', 'recurring', 'wallets', 'goals',
  'reports', 'calendar', 'insights', 'assistant', 'plans', 'settings', 'help',
]);

/// Pulls a trailing `SCREEN: <id>` marker off the model's answer, validating it
/// against the allowlist. Returns the cleaned answer + the screen id (or null).
function extractScreen(text: string): { answer: string; screen: string | null } {
  const m = text.match(/^[ \t]*SCREEN:[ \t]*([a-z_]+)[ \t]*$/im);
  if (!m) return { answer: text, screen: null };
  const id = m[1].toLowerCase();
  const answer = text.replace(m[0], '').trim();
  return { answer, screen: SCREENS.has(id) ? id : null };
}

async function callChat(
  p: typeof PROVIDERS[number],
  question: string,
): Promise<string> {
  const key = Deno.env.get(p.keyEnv);
  if (!key) throw new Error(`${p.keyEnv} ausente`);
  const ctrl = new AbortController();
  const t = setTimeout(() => ctrl.abort(), 12_000);
  try {
    const res = await fetch(p.url, {
      method: 'POST',
      signal: ctrl.signal,
      headers: {
        Authorization: `Bearer ${key}`,
        'Content-Type': 'application/json',
        'HTTP-Referer': 'https://saldocerto.devfrs.com',
        'X-Title': 'SaldoCerto',
      },
      body: JSON.stringify({
        model: p.model,
        temperature: 0.3,
        messages: [
          { role: 'system', content: KB },
          { role: 'user', content: question },
        ],
      }),
    });
    if (!res.ok) throw new Error(`${p.url} -> ${res.status}`);
    const data = await res.json();
    return data?.choices?.[0]?.message?.content ?? '';
  } finally {
    clearTimeout(t);
  }
}

Deno.serve(async (req) => {
  try {
    // Require a signed-in user (same as `ask`). Without this the endpoint is
    // reachable by anyone holding the app's anon key, which would let them burn
    // the shared LLM quota (GROQ_API_KEY / OPENROUTER_API_KEY). No DB is touched
    // beyond validating the JWT.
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
    for (const p of PROVIDERS) {
      if (!Deno.env.get(p.keyEnv)) continue;
      try {
        const raw = (await callChat(p, question)).trim();
        const { answer, screen } = extractScreen(raw);
        if (answer) return json({ answer, screen, via: p.name });
      } catch (e) {
        console.error(`help ${p.name} falhou:`, String((e as any)?.message ?? e));
      }
    }
    return json({
      answer:
        'Não consegui responder agora. Tente reformular, ou veja as perguntas frequentes e os guias abaixo.',
      screen: null,
      via: 'none',
    });
  } catch (e) {
    console.error('help error:', e);
    return json({ error: 'internal_error' }, 500);
  }
});
