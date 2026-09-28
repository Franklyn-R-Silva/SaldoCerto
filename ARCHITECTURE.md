# Arquitetura — SaldoCerto

Documento de referência da arquitetura do app. Para comandos e setup, veja o
`README.md`; para convenções ao editar o código, veja o `CLAUDE.md`.

## Visão geral

SaldoCerto é um app Flutter de finanças pessoais com backend **Supabase**
(autenticação + Postgres com Row Level Security). O usuário define um salário
mensal, distribui em categorias de orçamento, registra lançamentos e contas
fixas, e acompanha o saldo em um painel com gráfico. O idioma padrão é pt-BR;
en e es vêm dos ARB em `lib/l10n/`.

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
│  profiles · categories · transactions · recurring_bills · accounts · goals │
│  companies · company_members · company_transactions · … (+ Edge Functions) │
└────────────────────────────────────────────────────────────────────────────┘
```

## Camadas (organização por feature)

O projeto é **feature-first**: cada funcionalidade é uma pasta autocontida em
`lib/features/<nome>/`, e nada fora dela precisa saber como ela é implementada.
A convenção-alvo tem **quatro camadas**, sempre nesta ordem de dependência
(`presentation → application → data → domain`; nunca o inverso):

```
lib/features/<feature>/
├── domain/            # 1. DOMÍNIO — o que é o dado?
│   └── models/        #    classes puras e imutáveis (copyWith, fromMap, toInsert)
├── data/              # 2. DADOS — de onde vem o dado?
│   ├── <x>_repository.dart   # acesso ao Supabase / SQLite / arquivos
│   └── <x>_providers.dart    # injeção de dependência dos repositórios
├── application/       # 3. APLICAÇÃO — o cérebro e a regra de negócio
│   ├── <x>_controller.dart   # AsyncNotifier: processa a lógica e guarda o estado
│   └── <x>_service.dart      # lógica que orquestra múltiplos repositórios
└── presentation/      # 4. APRESENTAÇÃO — como mostrar o dado?
    ├── screens/       #    telas completas (<x>_screen.dart)
    └── widgets/       #    componentes visuais exclusivos desta feature
```

Regras de cada camada:

- **domain/** — modelos imutáveis simples (`copyWith` + `fromMap`/`toInsert`/
  `toUpdate`). Sem freezed/codegen; conversão de/para `Map` feita à mão. Não
  importa Flutter nem Supabase — é Dart puro.
- **data/** — um repositório que encapsula o `SupabaseClient`. Captura exceções
  de baixo nível e relança um `Failure` (via `mapError`), que também registra a
  causa raiz no `logger`. Entidades com espelho offline passam pelo
  `OfflineGateway` (`core/offline/`) em vez de falar direto com o PostgREST.
- **application/** — controllers Riverpod (`AsyncNotifier`), providers derivados
  e serviços. É onde mora a regra de negócio; não conhece widgets.
- **presentation/** — apenas telas e widgets. Lê estado com `ref.watch(...)` e
  dispara ações no controller; não chama repositório direto.

Código compartilhado por mais de uma feature fica em `lib/core/`; a casca do app
(tema, rotas, `MaterialApp`) em `lib/app/`; os textos traduzidos em `lib/l10n/`.

Os imports são **absolutos** (`package:saldocerto/...`). Import relativo carrega a
profundidade do diretório, então mover um arquivo obriga a reescrever `../../` nele
e em todos que o importam — foi o custo real deste refactor. Import absoluto
atravessa qualquer mudança de pasta intacto.

Duas exceções deliberadas à convenção:

- **`data/` não tem um `<x>_providers.dart` separado.** O provider de injeção do
  repositório é declarado no próprio arquivo do repositório (ex.:
  `transactionRepositoryProvider` em `transactions/data/transaction_repository.dart`),
  que é onde ele já vivia. Os arquivos `*_providers.dart` do projeto são todos de
  **estado derivado** e por isso ficam em `application/`.
- **`domain/` guarda os modelos em `models/`, mas mantém na raiz** as bibliotecas
  de função pura e os registries — `goal_pace.dart`, `competence.dart`,
  `installment_math.dart` (matemática de domínio) e `category_icons.dart`,
  `company_logos.dart` (tabelas de lookup). `models/` é só para classes que
  representam o dado.

Features no estilo **portas e adapters** (hoje só `calculators/`) podem acrescentar
três subpastas opcionais, sem mudar a direção das dependências:

- `domain/usecases/` — casos de uso puros (`final class` com `call()`), injetados
  por `Provider` em `application/` para poderem ser sobrescritos em teste.
- `domain/ports/` — interfaces de saída (`abstract interface class`) de que a
  feature precisa; `data/` e `presentation/adapters/` as implementam.
- `presentation/adapters/` — adapters que atravessam para outra feature pela UI
  (ex.: `ExpenseSheetExportAdapter` abre o sheet de lançamento pré-preenchido). A
  tela da feature é o *composition root* que decide quais adapters oferecer.

### Mapa do `lib/`

```
lib/
├── main.dart                     # bootstrap: dotenv, intl pt-BR, Supabase.initialize
├── app/
│   ├── app.dart                  # MaterialApp.router + tema + locale
│   ├── theme/app_theme.dart      # Material 3, IBM Plex Sans, tokens (cores/spacing)
│   └── router/app_router.dart    # go_router + guard de auth
├── l10n/                         # ARB (pt/en/es) + AppLocalizations gerado + resolver
├── core/
│   ├── ads/                      # AdMob: banners e gating por plano
│   ├── analytics/                # eventos de uso
│   ├── config/env.dart           # lê .env (dotenv) com fallback --dart-define
│   ├── error/                    # Failure + mapError (traduz + loga)
│   ├── formatting/               # Formatters pt-BR (R$, datas), MonthRange
│   ├── logging/app_logger.dart   # Logger central (verbose em debug)
│   ├── notifications/            # lembretes locais (contas, orçamento)
│   ├── offline/                  # espelho SQLite, outbox, sync engine/controller
│   ├── privacy/                  # consentimento e modo privado (ocultar valores)
│   ├── purchases/                # in-app purchase + estado premium
│   ├── security/                 # app lock (biometria) + LockGate
│   ├── session/                  # user_scoped_prefs, app_context, flags por conta
│   ├── supabase/                 # providers do SupabaseClient e do estado de auth
│   ├── support/                  # canais de suporte / contato
│   ├── version/app_version.dart  # versão via package_info_plus (fonte: pubspec)
│   └── widgets/                  # AsyncValueView, state views, MoneyField,
│       ├── animations/           #   MonthSwitcher, AppDrawer, bottom sheets…
│       ├── calendar/             #   grade de calendário compartilhada
│       ├── drawer/               #   modelo do menu lateral (pessoal + empresa)
│       └── form_fields/          #   campos de formulário reaproveitados
└── features/
    ├── about/           # tela "sobre o app"
    ├── accounts/        # contas e cartões de crédito (+ faturas)
    ├── assistant/       # "Pergunte ao SaldoCerto": chat MSLR + histórico local
    ├── auth/            # login/cadastro, AuthRepository, authController
    ├── budget/          # categorias + limites
    ├── calculators/     # calculadoras de mercado e combustível (offline, portas/adapters)
    ├── calendar/        # calendário financeiro pessoal
    ├── company/         # 🏢 Modo Empresa (feature maior — ver seção própria)
    ├── dashboard/       # painel: saldo, gráficos, progresso de orçamento
    ├── data_management/ # backup/exportação e limpeza de dados
    ├── goals/           # metas de poupança + reserva de emergência
    ├── help/            # central de ajuda (FAQ + busca com IA)
    ├── home/            # HomeGate (onboarding vs shell), MainShell, tutoriais
    ├── insights/        # dicas e alertas derivados dos gastos
    ├── onboarding/      # primeiro acesso: salário + categorias iniciais
    ├── profile/         # perfil + salário
    ├── recurring/       # contas fixas
    ├── reports/         # relatórios, tendências, retrospectiva anual, CSV/PDF
    ├── search/          # busca global de lançamentos
    ├── settings/        # preferências: conta, aparência, notificações, privacidade, planos
    ├── transactions/    # lançamentos por mês
    └── widget/          # widget de home screen do sistema (saldo)
```

### Modo Empresa (`features/company/`)

É a maior feature do app (~40 arquivos) e funciona como um "app dentro do app":
tem shell, drawer e navegação próprios (`company_shell.dart`, `company_drawer.dart`,
`mode_switch_button.dart`), e repete a mesma divisão de camadas com um conjunto
paralelo de modelos e repositórios:

- **domain/** — `company`, `company_tx`, `company_category`, `company_member`,
  `company_cost_center`, `company_recurring_bill`, `company_tax_rate`,
  `company_dre`, `company_cash_flow`, `company_calendar`, `company_expense_event`.
- **data/** — repositórios de empresa, categorias, lançamentos, recorrentes,
  centros de custo, aprovações, impostos e assistente.
- **presentation/** — telas de home, lançamentos, categorias, relatórios/DRE,
  calendário, membros, centros de custo, aprovações, assistente e configurações.

Widgets compartilhados entre pessoal e empresa (calendário, `MoneyLineItem`,
`CategoryProgressBar`, campos de formulário, drawer) vivem em `core/widgets/` —
**não duplique um widget em `company/`** se ele já serve às duas experiências.

## Gerência de estado (Riverpod 3)

- **Controllers** são `AsyncNotifier<T>` expostos por `AsyncNotifierProvider`. As
  mutações chamam um `_reload()` privado que faz `state = AsyncLoading()` seguido
  de `state = await AsyncValue.guard(...)`.
- **Riverpod 3 não tem `valueOrNull`.** Para ler o dado atual de um provider async
  usa-se `ref.watch(x).asData?.value` (padrão em todo o projeto).
- **Providers derivados** são `Provider`s simples que combinam os async providers,
  ex.: `remainingProvider`, `categorySpendProvider`
  (`features/dashboard/application/dashboard_providers.dart`).
- O **mês selecionado** é um `NotifierProvider<SelectedMonth, DateTime>`; o
  controller de lançamentos observa esse provider no `build()`, então trocar de mês
  refaz a busca automaticamente.

## Navegação e fluxo de auth

- `app/router/app_router.dart`: o go_router protege tudo atrás da autenticação e
  reavalia o redirect a cada mudança de auth (um `ValueNotifier` é incrementado a
  partir do `authStateChangesProvider`). Após login/logout o redirect cuida da
  navegação — as telas normalmente não fazem `push` manual.
- `features/home/presentation/screens/home_gate.dart` decide o destino pós-login:
  onboarding enquanto `profile.hasSalary` for falso, senão o `MainShell` (bottom
  nav: Início / Lançamentos / Orçamento / Contas). Formulários de adicionar/editar
  são **modal bottom sheets** (`show*FormSheet`) e diálogos, não rotas.

## Dados e segurança (Supabase)

- Schema em `supabase/migrations/`, começando em `0001_init.sql` e aplicado
  manualmente no SQL Editor (não há `supabase db push` configurado).
- Tabelas base: `profiles`, `categories`, `transactions`, `recurring_bills`,
  mais as adicionadas por migrações posteriores (contas/cartões, metas, e todo o
  conjunto do Modo Empresa). Todas com **RLS** `auth.uid() = user_id` (profiles
  usam `id`; as tabelas de empresa checam a associação em `company_members`). Um
  trigger (`on_auth_user_created`) cria a linha de `profiles` no cadastro.
- Config em runtime via `.env` (flutter_dotenv) com fallback para
  `--dart-define-from-file`. **Apenas a chave publishable/anon** vai no cliente; a
  chave service/secret nunca entra no app nem no git.
- **Edge Functions** (`supabase/functions/`, Deno): `verify-purchase` (valida a
  compra no Google Play + antifraude de token), `ask` (assistente MSLR, ver
  abaixo), `ask-company` (mesmo padrão para o Modo Empresa), `help` (busca na
  central de ajuda) e `company-invite-email` (convite de membro por e-mail).
  Guardam segredos (service role, chaves de LLM) em **secrets do Supabase** —
  nunca no app.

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
