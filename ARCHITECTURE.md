# Arquitetura — SaldoCerto

Documento de referência da arquitetura do app. Para comandos e setup, veja o
`README.md`; para convenções ao editar o código, veja o `CLAUDE.md`.

## Visão geral

SaldoCerto é um app Flutter de finanças pessoais com backend **Supabase**
(autenticação + Postgres com Row Level Security). O usuário define um salário
mensal, distribui em categorias de orçamento, registra lançamentos e contas
fixas, e acompanha o saldo em um painel com gráfico. Toda a UI é pt-BR.

```
┌──────────────────────────── Flutter (cliente) ────────────────────────────┐
│  UI (widgets/screens)                                                      │
│      │ watch/read (Riverpod)                                               │
│  Controllers (AsyncNotifier)   ← estado AsyncValue<T>                      │
│      │                                                                     │
│  Repositories (data/)          ← try/catch → Failure (mapError + logger)   │
│      │ SupabaseClient                                                      │
└──────┼─────────────────────────────────────────────────────────────────────┘
       │ HTTPS (PostgREST + GoTrue)
┌──────▼─────────────────────────── Supabase ───────────────────────────────┐
│  Auth (e-mail/senha, Google OAuth)   Postgres + RLS (auth.uid() = user_id) │
│  profiles · categories · transactions · recurring_bills                    │
└────────────────────────────────────────────────────────────────────────────┘
```

## Camadas (organização por feature)

Cada feature em `lib/features/<nome>/` tem até três camadas:

- **domain/** — modelos imutáveis simples (`copyWith` + `fromMap`/`toInsert`/
  `toUpdate`). Sem freezed/codegen; conversão de/para `Map` feita à mão.
- **data/** — um repositório que encapsula o `SupabaseClient`. Captura exceções
  de baixo nível e relança um `Failure` (via `mapError`), que também registra a
  causa raiz no `logger`.
- **presentation/** — controllers Riverpod + telas/widgets.

Código compartilhado fica em `lib/core/` e a casca do app em `lib/app/`.

```
lib/
├── main.dart                     # bootstrap: dotenv, intl pt-BR, Supabase.initialize
├── app/
│   ├── app.dart                  # MaterialApp.router + tema + locale pt-BR
│   ├── theme/app_theme.dart      # Material 3, IBM Plex Sans, tokens (cores/spacing)
│   └── router/app_router.dart    # go_router + guard de auth
├── core/
│   ├── config/env.dart           # lê .env (dotenv) com fallback --dart-define
│   ├── supabase/                 # providers do SupabaseClient e do estado de auth
│   ├── logging/app_logger.dart   # Logger central (verbose em debug)
│   ├── error/                    # Failure + mapError (traduz + loga)
│   ├── formatting/               # Formatters pt-BR (R$, datas), MonthRange
│   ├── version/app_version.dart  # versão via package_info_plus (fonte: pubspec)
│   └── widgets/                  # AsyncValueView, state views, MoneyField, MonthSwitcher
└── features/
    ├── auth/         # login/cadastro, AuthRepository, authController
    ├── profile/      # perfil + salário
    ├── onboarding/   # primeiro acesso: salário + categorias iniciais
    ├── home/         # HomeGate (onboarding vs shell) + MainShell (bottom nav)
    ├── budget/       # categorias + limites
    ├── transactions/ # lançamentos por mês
    ├── recurring/    # contas fixas
    ├── dashboard/    # painel: saldo, gráfico, progresso de orçamento
    └── assistant/    # "Pergunte ao SaldoCerto": chat MSLR + histórico local
```

## Gerência de estado (Riverpod 3)

- **Controllers** são `AsyncNotifier<T>` expostos por `AsyncNotifierProvider`. As
  mutações chamam um `_reload()` privado que faz `state = AsyncLoading()` seguido
  de `state = await AsyncValue.guard(...)`.
- **Riverpod 3 não tem `valueOrNull`.** Para ler o dado atual de um provider async
  usa-se `ref.watch(x).asData?.value` (padrão em todo o projeto).
- **Providers derivados** são `Provider`s simples que combinam os async providers,
  ex.: `remainingProvider`, `categorySpendProvider`
  (`features/dashboard/presentation/dashboard_providers.dart`).
- O **mês selecionado** é um `NotifierProvider<SelectedMonth, DateTime>`; o
  controller de lançamentos observa esse provider no `build()`, então trocar de mês
  refaz a busca automaticamente.

## Navegação e fluxo de auth

- `app/router/app_router.dart`: o go_router protege tudo atrás da autenticação e
  reavalia o redirect a cada mudança de auth (um `ValueNotifier` é incrementado a
  partir do `authStateChangesProvider`). Após login/logout o redirect cuida da
  navegação — as telas normalmente não fazem `push` manual.
- `features/home/presentation/home_gate.dart` decide o destino pós-login:
  onboarding enquanto `profile.hasSalary` for falso, senão o `MainShell` (bottom
  nav: Início / Lançamentos / Orçamento / Contas). Formulários de adicionar/editar
  são **modal bottom sheets** (`show*FormSheet`) e diálogos, não rotas.

## Dados e segurança (Supabase)

- Schema em `supabase/migrations/0001_init.sql`, aplicado manualmente no SQL Editor.
- Tabelas: `profiles`, `categories`, `transactions`, `recurring_bills`. Todas com
  **RLS** `auth.uid() = user_id` (profiles usam `id`). Um trigger
  (`on_auth_user_created`) cria a linha de `profiles` no cadastro.
- Config em runtime via `.env` (flutter_dotenv) com fallback para
  `--dart-define-from-file`. **Apenas a chave publishable/anon** vai no cliente; a
  chave service/secret nunca entra no app nem no git.
- **Edge Functions** (`supabase/functions/`, Deno): `verify-purchase` (valida a
  compra no Google Play + antifraude de token) e `ask` (assistente MSLR, ver
  abaixo). Guardam segredos (service role, chaves de LLM) em **secrets do
  Supabase** — nunca no app. As migrações vão de `0001` a `0023`.

## Assistente de IA — "Pergunte ao SaldoCerto" (MSLR)

`features/assistant/` implementa um chat que responde perguntas em linguagem
natural sobre as finanças **sem alucinar números**, no padrão **MSLR**
(Multi-Step Logical Reasoning). A IA nunca faz conta nem toca o banco:

1. **Roteador (IA):** classifica a intenção e extrai parâmetros, devolvendo JSON.
   É uma **cascata de LLMs gratuitas** com fallback —
   `Groq → OpenRouter → roteador por palavra-chave` (o último em código puro, sem
   LLM). Cada degrau sem secret é pulado; o keyword nunca cobra nem falha 100%.
2. **Cálculo (RPCs sob RLS):** as funções `assistant_*` no Postgres (migração
   `0023`, `security invoker`) fazem a conta exata. Rodando com o JWT do usuário,
   a RLS (`auth.uid() = user_id`) garante que só entram os dados do dono.
3. **Resposta (template):** o texto pt-BR é montado **em código** (não em LLM),
   então nenhum número financeiro sai para uma IA — privado e sem custo de LLM.

A orquestração roda numa **Edge Function** (`supabase/functions/ask/`), com as
chaves de LLM em secrets do Supabase. Busca semântica/embeddings usam `pgvector`
(migração `0022`, `match_transactions`).

No cliente, o `AssistantController` mantém um **histórico de conversas por conta,
persistido no dispositivo** (SharedPreferences user-scoped, re-key no
`authUserIdProvider` — mesmo padrão de isolamento multi-conta do resto do app).
Cada resposta exibe qual roteador respondeu ("via …") e as mensagens são copiáveis.

## Configuração (.env / --dart-define)

`Env` (`core/config/env.dart`) lê primeiro do `.env` (bundleado como asset) e cai
para `--dart-define`. Assim funcionam tanto `flutter run` quanto
`flutter run --dart-define-from-file=env.json`. Chaves: `SUPABASE_URL`,
`SUPABASE_ANON_KEY`, `GOOGLE_WEB_CLIENT_ID`.

## Versionamento

Automático via **Release Please** (`.github/workflows/release-please.yml`) a partir
de Conventional Commits: `feat:` → minor, `fix:` → patch, `feat!:`/`BREAKING` →
major. A action mantém um "Release PR" com o bump no `pubspec.yaml` + `CHANGELOG.md`;
ao dar merge, cria a tag `vX.Y.Z` e o GitHub Release. A fonte da verdade da versão é
o `version:` do `pubspec.yaml`; o app a exibe via `package_info_plus`
(`core/version/app_version.dart`). `scripts/gen_version.dart` gera um `version.json`
(gitignored) com metadados de git para build/CI.

## Testes

- **Unitários/widget** em `test/`, organizados **espelhando `lib/`**
  (`test/core/<subsistema>/`, `test/features/<feature>/`), com `flutter_test` +
  `mocktail`: formatação (`Formatters`), regras de orçamento (`CategorySpend`),
  metas, contas, isolamento multi-conta, plano/premium, notificações, app lock, o
  `AuthController` (repositório mockado via `ProviderContainer` + override) e o
  espelho offline (SQLite in-memory via `sqflite_common_ffi`).
- **E2E** em `integration_test/` com o pacote oficial `integration_test`: montam a
  árvore inteira (router, temas, i18n). O boot deslogado é determinístico (mocka o
  `SupabaseClient`); fluxos autenticados apontam para um Supabase de teste. Rodam
  num emulador Android no CI (`.github/workflows/e2e.yml`).
- Repositórios que só encadeiam o `SupabaseClient` seguem cobertos por E2E +
  verificação manual, não por unidade.
