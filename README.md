<div align="center">

  <img src="assets/images/saldocerto_logo.png" alt="Logo do SaldoCerto" width="160" />

  <h1>SaldoCerto</h1>

  <p>
    App Flutter para organizar sua vida financeira a partir do salário: defina sua renda
    mensal, distribua em categorias de orçamento, registre despesas e contas fixas, e
    acompanhe quanto ainda sobra (o <b>"saldo certo"</b>) em um painel com gráficos.
  </p>

  <p><b>Backend:</b> Supabase (auth + Postgres com RLS) &middot; <b>UI</b> em pt-BR</p>

  <p>
    <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
    <img src="https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white" alt="Dart" />
    <img src="https://img.shields.io/badge/Riverpod-1867C0?style=for-the-badge&logo=flutter&logoColor=white" alt="Riverpod" />
    <img src="https://img.shields.io/badge/Supabase-3FCF8E?style=for-the-badge&logo=supabase&logoColor=white" alt="Supabase" />
    <img src="https://img.shields.io/badge/PostgreSQL-4169E1?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL" />
    <img src="https://img.shields.io/badge/Material%203-757575?style=for-the-badge&logo=materialdesign&logoColor=white" alt="Material 3" />
  </p>

</div>

## Links

- **App (web):** _preencha aqui a URL do deploy quando existir_
- **Repositório:** https://github.com/Franklyn-R-Silva/SaldoCerto
- **Supabase (painel do projeto):** https://supabase.com/dashboard/project/your-project-ref
- **Google Cloud (credenciais OAuth):** https://console.cloud.google.com/apis/credentials
- **Política de Privacidade:** `docs/privacy-policy.html` — publique via GitHub Pages
  (Settings → Pages → branch `main`, pasta `/docs`) no domínio custom fixado em
  `docs/CNAME`. Fica em
  `https://saldocerto.devfrs.com/privacy-policy.html`, o link usado no app
  (`about_screen.dart`). Requer um registro DNS CNAME `saldocerto` → `franklyn-r-silva.github.io`.

## Stack

- 💙 **Flutter 3.44+ / Dart 3.12+**
- 🧩 **Riverpod** (`flutter_riverpod`) para estado
- 🧭 **go_router** para navegação (com guard de autenticação)
- ⚡ **supabase_flutter** (auth por e-mail/senha + Google, dados via PostgREST)
- 📴 **Offline-first**: espelho local **sqflite** + fila de sincronização; **connectivity_plus**
- 📊 **fl_chart** (gráficos), 🔤 **google_fonts** (IBM Plex Sans), 🌎 **intl** (pt-BR / en / es)
- 🔒 **local_auth** (bloqueio biométrico), 🔔 **flutter_local_notifications**
- 💳 **Freemium via Pix/Stripe** (0% de corte, **sem anúncios**) — `in_app_purchase`/AdMob legados, desligados por padrão
- 🐞 **firebase_crashlytics** (relatório de erros — grátis; ativado com `google-services.json`)
- 🤖 **Assistente de IA** ("Pergunte ao SaldoCerto") — cascata de LLMs grátis (Groq → OpenRouter → palavra-chave) + cálculo determinístico sob RLS ([seção dedicada](#assistente-de-ia--pergunte-ao-saldocerto))

## Arquitetura

Organização por feature (`lib/features/<feature>/{data,domain,presentation}`) com
uma camada `core` compartilhada, estado com Riverpod e repositórios sobre o
Supabase. Veja **`ARCHITECTURE.md`** para o mapa completo e `CLAUDE.md` para as
convenções de código.

### Offline-first

Em `lib/core/offline/`: um **espelho SQLite** (`sqflite`) dos dados do Supabase +
uma **fila de mutações** (outbox). Os repositórios passam pelo `OfflineGateway`,
que decide por chamada se lê do servidor (atualizando o cache), serve o espelho
local, ou enfileira a escrita para replay. O `SyncController` drena a fila no
login e ao reconectar, e limpa o cache no logout. Sem rede, o app mostra os
últimos dados e aceita criar/editar/excluir; ao voltar a conexão, tudo sincroniza.
Um banner discreto indica o estado offline. (Web roda online-only — SQLite não tem
backend web.)

### Tutoriais

Tour interativo (spotlight, `showcaseview`) + tutoriais por tela, exibidos **uma
vez** para usuários novos e re-assistíveis na tela de **Ajuda**. O progresso
(`tutorials_seen`/`tutorials_armed`) fica em `profiles` (Supabase), então acompanha
a conta entre aparelhos e anda no espelho offline.

## Pré-requisitos

- Flutter SDK instalado (`flutter doctor`)
- Um projeto Supabase

## Configuração

### 1. Variáveis de ambiente

A configuração é lida em tempo de execução — **nunca** fica hardcoded no código. Há
duas formas (a primeira é a recomendada):

**Opção A — arquivo `.env` (recomendada).** Copie o exemplo e preencha:

```bash
cp .env.example .env
```

```dotenv
SUPABASE_URL=https://<seu-ref>.supabase.co
SUPABASE_ANON_KEY=sb_publishable_...      # chave PUBLICÁVEL (anon), nunca a secret
GOOGLE_WEB_CLIENT_ID=...apps.googleusercontent.com   # opcional (login Google)
ADMOB_BANNER_ID=                          # anúncios DESATIVADOS (kAdsEnabled=false); só usado se religados
LAUNCH_OFFER=                             # opcional (true) — badge "Oferta de lançamento" na página de planos
# Freemium via Pix/Stripe (0% de corte de loja). A chave Pix não é segredo (é um
# endereço de recebimento) — tem default no código; sobrescreva aqui se quiser.
PIX_KEY=                                  # chave Pix que recebe o Premium (EVP/e-mail/telefone/CPF)
PIX_MERCHANT_NAME=                        # nome do recebedor (ASCII, ≤25 chars) mostrado no app do banco
PIX_MERCHANT_CITY=                        # cidade do recebedor (ASCII, ≤15 chars)
STRIPE_PAYMENT_LINK=                      # opcional — Stripe Payment Link (vazio esconde o botão de cartão)
```

> Crash reporting usa **Firebase Crashlytics** (grátis) — não vai no `.env`; é
> ativado colocando `android/app/google-services.json` (do seu projeto Firebase).

Com isso você roda só com `flutter run` (o `.env` é lido via `flutter_dotenv`).

**Opção B — `--dart-define-from-file`.** Copie `env.example.json` → `env.json` e
passe `--dart-define-from-file=env.json` ao rodar/buildar. Útil em CI.

> ⚠️ **Segurança:** use apenas a chave **publishable/anon**. A `service_role` /
> `secret` key jamais deve ir para o app ou para o git. `.env` e `env.json` estão
> no `.gitignore`.

### 2. Banco de dados (rode uma vez)

No painel do Supabase → **SQL Editor** → New query, cole e execute **na ordem** o
conteúdo de cada arquivo em `supabase/migrations/`:

| Migração | O que adiciona |
|---|---|
| `0001_init.sql` | Tabelas base (`profiles`, `categories`, `transactions`, `recurring_bills`) + **RLS** + trigger que cria o perfil no cadastro |
| `0002_installments_and_goals.sql` | Colunas de parcelamento em `transactions` + tabela `savings_goals` (metas) |
| `0003_recurring_period.sql` | `start_month`/`total_months` em `recurring_bills` (contas fixas permanentes ou por período) |
| `0004_accounts.sql` | `accounts` (carteiras/cartões) + `account_id` em `transactions` |
| `0005_delete_account.sql` | RPC `delete_user()` (o usuário exclui a própria conta, cascade) |
| `0006_transfer_group.sql` | `transfer_group` em `transactions` (vincula as duas pernas de uma transferência) |
| `0007_account_opening_balance.sql` | `opening_balance` em `accounts` + view `account_balances` |
| `0008_category_rollover.sql` | `rollover_enabled` em `categories` (saldo que sobra passa para o mês seguinte) |
| `0009_transaction_tags.sql` | `tags` (`text[]`) em `transactions` |
| `0010_recurring_type.sql` | `type` em `recurring_bills` (despesa fixa vs. receita recorrente) |
| `0011_tutorial_progress.sql` | `tutorials_seen`/`tutorials_armed` em `profiles` (progresso dos tutoriais, cross-device) |
| `0012_fix_delete_account.sql` | Endurece `delete_user()`: apaga os dados de todas as tabelas explicitamente (LGPD) |
| `0013_profile_plan.sql` | `plan` em `profiles` (espelho do plano comprado: `free`/`no_ads`/`pro`, server-side) |
| `0014_budget_method.sql` | `budget_method` em `profiles` + `bucket` em `categories` (método **50/30/20**) |
| `0015_goal_target_date.sql` | `target_date` em `savings_goals` (prazo da meta + depósito mensal sugerido) |
| `0016_transaction_competence.sql` | `competence_date` em `transactions` — mês em que a compra **conta** (fatura do cartão), separado da data da compra |
| `0017_competence_never_null.sql` | Trigger que garante `competence_date` nunca nulo (preenche com `occurred_on`) — evita transação sumir do painel em clientes antigos |
| `0018_security_and_perf_hardening.sql` | Endurecimento: RLS via `(select auth.uid())` (perf), índices de FK, `search_path` fixo em função |
| `0019_revoke_definer_from_public.sql` | Revoga `execute` de `public` nas funções `SECURITY DEFINER` de gatilho (fecha os avisos do linter) |
| `0020_verified_purchases.sql` | Tabela `verified_purchases` — antifraude: vincula cada `purchaseToken` a uma conta (usada pela edge function) |
| `0021_transaction_source.sql` | `source`/`external_id`/`synced_at` em `transactions` — preparação p/ ingestão automática (import/notificação/Open Finance) + dedup |
| `0022_pgvector.sql` | Extensão `vector` + coluna `embedding` + índice HNSW + `match_transactions` (busca semântica sob RLS) — base do assistente de IA |
| `0023_assistant_rpcs.sql` | RPCs `assistant_*` (saldo, gasto por categoria/tag, top, previsão), `security invoker` — cálculo determinístico do assistente |
| `0024_assistant_more_intents.sql` | RPCs `assistant_compara` (comparar 2 meses) e `assistant_lista_categoria` (listar transações) — intents extras do assistente |
| `0025_assistant_conversations.sql` | Tabela `assistant_conversations` + RLS — sincroniza o histórico do assistente entre dispositivos (o app também guarda local) |

> Rode **todas, em ordem**, antes de usar o app. Não há `supabase db push` — a
> aplicação é manual pelo SQL Editor.
>
> Após aplicar mudanças de schema, rode o **Database Linter** (Supabase → Advisors,
> ou o MCP do Supabase) para pegar RLS faltante e gargalos de performance.

### 3. Rodar (modo desenvolvimento)

Checklist rápido ao clonar / trocar de computador:

```bash
flutter pub get              # baixa as dependências
cp .env.example .env         # crie o .env e preencha (passo 1) — sem ele o build falha
flutter run                  # roda no celular/emulador usando o .env
```

> ℹ️ O `.env` é empacotado como **asset** (`pubspec.yaml`), então ele **precisa existir**
> antes do build e uma mudança nele só vale com **rebuild** (`flutter run` de novo, não
> hot reload).

Outras formas de rodar:

```bash
# no navegador com porta fixa (para testar o login Google no web):
flutter run -d chrome --web-port=8080
# usando a Opção B (env.json) em vez do .env:
flutter run --dart-define-from-file=env.json
```

> ⚠️ **Login com Google no celular parou de funcionar ao trocar de PC?** Isso é
> esperado — cada computador tem uma `debug.keystore` diferente. Veja
> [Trocou de computador?](#trocou-de-computador-erro-16-account-reauth-failed) abaixo.

## Login com Google (opcional)

O login por e-mail/senha funciona assim que a migração roda. O Google usa **sign-in
nativo no celular** (seletor de contas do Android, sem navegador, via `google_sign_in` +
`signInWithIdToken`) e **OAuth por navegador na web**. Para habilitar:

São necessários **dois clientes OAuth diferentes** no [Google Cloud Console](https://console.cloud.google.com/apis/credentials), cada um com um papel — **os dois precisam existir ao mesmo tempo**:

| Cliente OAuth | Para que serve | O ID dele vai onde |
|---|---|---|
| **Aplicativo da Web** | Gera o token (`idToken`) que o Supabase aceita | `GOOGLE_WEB_CLIENT_ID` no `.env` **e** Client ID + Secret no Supabase |
| **Android** | Faz o Google confiar no app pela assinatura (package + SHA-1) | **Em lugar nenhum do código** — só existe no Console |

> 🔑 **Mesmo rodando sempre no Android**, o `GOOGLE_WEB_CLIENT_ID` é sempre o ID do
> cliente **Web** (é o `serverClientId` do `google_sign_in`). O "WEB" no nome **não**
> significa "versão web do app". Nunca use o ID do cliente Android no `.env`.

Passos:

1. **Cliente Aplicativo da Web** — anote o **Client ID** e gere o **Client Secret** (`GOCSPX-...`).
   Em **URIs de redirecionamento autorizados**, adicione `https://<seu-ref>.supabase.co/auth/v1/callback`;
   para testar no Chrome, adicione `http://localhost:8080` em **Origens JavaScript autorizadas**.
2. **Cliente Android** — com o **package** `com.franklyn.saldocerto` e o **SHA-1** da sua
   máquina (veja [Trocou de computador?](#trocou-de-computador-erro-16-account-reauth-failed)).
   Para release/Play Store, adicione depois o SHA-1 da chave de release.
3. No **Supabase → Authentication → Providers → Google**: habilite, informe o **Client ID
   e o Client Secret do cliente Web**, e **ative "Skip nonce checks"** (o fluxo nativo não
   envia nonce — sem isso o login no celular falha).
4. Preencha `GOOGLE_WEB_CLIENT_ID` no `.env` com o **Client ID do cliente Web**. O botão do
   Google só aparece quando esse valor está definido.
5. Para o login Google **na web**, adicione `http://localhost:8080` em
   **Authentication → URL Configuration → Redirect URLs** e rode com `--web-port=8080`.

> No **celular** abre a folha nativa de contas (nenhum navegador). Na **web**, o retorno é
> pela origem `http://localhost:8080`.

### Trocou de computador? (erro `[16] Account reauth failed`)

Se o login com Google no celular **para de funcionar numa máquina nova** — o log mostra
`GoogleSignInException: code=canceled, description=[16] Account reauth failed` — a causa é
quase sempre esta: **cada computador gera a sua própria `~/.android/debug.keystore`, com um
SHA-1 diferente**. Como o build de desenvolvimento é assinado com essa chave de debug, o
Google não reconhece o app até você **cadastrar o SHA-1 daquele PC** no cliente OAuth Android.

**Correção (uma vez por computador):**

1. Descubra o SHA-1 de debug da máquina atual:

   ```bash
   # Linux/macOS (keytool no PATH):
   keytool -list -v -keystore ~/.android/debug.keystore \
     -alias androiddebugkey -storepass android -keypass android | grep SHA1

   # Windows (keytool costuma vir só com o Android Studio):
   & "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -list -v \
     -keystore "$env:USERPROFILE\.android\debug.keystore" \
     -alias androiddebugkey -storepass android -keypass android
   ```

2. No [Google Cloud Console → Credenciais](https://console.cloud.google.com/apis/credentials),
   abra o **cliente OAuth do tipo Android** (package `com.franklyn.saldocerto`) e **adicione
   o novo SHA-1**. Um mesmo cliente aceita vários SHA-1, então você pode ir acumulando o de
   cada PC — ou criar um cliente Android por máquina. **Não mexa no `.env`.**
3. Aguarde alguns minutos (pode levar de 5 min a horas para propagar), **desinstale** o app
   do celular e rode `flutter run` de novo.

> 💡 **Cansou de repetir isso a cada PC?** Uma alternativa é versionar uma `debug.keystore`
> fixa no repositório e apontar o `signingConfig` de debug do Gradle para ela — assim o
> SHA-1 fica **igual em todas as máquinas** e você cadastra uma vez só. É seguro para uma
> keystore de *debug* (não é a de release). Peça ajuda se quiser configurar isso.

## Versão premium (freemium via Pix/Stripe)

O modelo de receita segue o **Conselho de LLMs** (ver `conselho-monetizacao-saldocerto.md`):
**sem anúncios** e cobrança direta **fora da loja** (Pix/Stripe, 0% de corte),
não Play Billing.

- **Anúncios desativados** — `kAdsEnabled = false` em `lib/core/config/feature_flags.dart`.
  O banner (`lib/core/ads/`) e o card de upsell renderizam nada. Religar = inverter o booleano.
- **Premium é cobrado por Pix** (Copia-e-Cola gerado em código, `lib/core/purchases/pix_payload.dart`,
  com CRC16 válido) **ou Stripe Payment Link** opcional. Preço-âncora de validação: **R$ 9,90**
  (pagamento único). Tela em `lib/features/settings/presentation/screens/premium_screen.dart`.
- **Concessão manual (MVP):** após o Pix cair, marque `profiles.plan = 'pro'` no Supabase.
  O entitlement (`premiumUnlockedProvider` em `core/purchases/premium_access.dart`) lê
  `profiles.plan == 'pro'` **ou** uma compra de loja legada — então os gates liberam sozinhos.
- **Gatilhos de paywall (grátis × pago):** relatórios anuais / histórico completo, metas
  ilimitadas (grátis = 1), categorias ilimitadas (grátis = 8), export. Limites em
  `premium_access.dart` (`kFreeGoalLimit`/`kFreeCategoryLimit`).
- **Kill switch:** `kFreemiumEnabled = false` desbloqueia tudo para todos (reverter o paywall).

> A chave Pix é um **endereço de recebimento** (não é segredo): tem default no código e
> pode ser sobrescrita por `PIX_KEY`/`PIX_MERCHANT_NAME`/`PIX_MERCHANT_CITY` no `.env`.
> O Stripe entra com `STRIPE_PAYMENT_LINK`.

### Play Billing legado (opcional)

A infra de **in-app purchase** (`lib/core/purchases/premium_controller.dart`,
`premium_remove_ads`/`premium_pro`) continua no código e é honrada pelo entitlement,
mas **não é o caminho primário** — o Conselho preferiu Pix/Stripe. Os detalhes de
AdMob/Play Billing abaixo valem só se você religar esse caminho.

<details>
<summary>Detalhes AdMob + Play Billing (legado)</summary>

**AdMob** (`google_mobile_ads`):
- O **App ID** fica no `AndroidManifest.xml` (`com.google.android.gms.ads.APPLICATION_ID`)
  e já é o **App ID real** da conta AdMob (não mais o de teste).
- O **ad unit** do banner vem de `ADMOB_BANNER_ID` no `.env`. Vazio → anúncio de
  **teste** no debug e **nenhum** no release (nunca sobe anúncio de teste para produção).
- Crie uma conta em [AdMob](https://admob.google.com), registre o app, e gere um
  ad unit de banner. Vincule ao AdMob na Play Console.

**Compra premium** (`in_app_purchase` / Google Play Billing):
- Na **Play Console → Monetização → Produtos → Produtos no app**, crie **dois
  produtos não consumíveis** com os IDs exatos **`premium_remove_ads`** (R$ 4,99)
  e **`premium_pro`** (R$ 9,99).
- Play Billing é a fonte da verdade: as compras ficam atreladas à conta Google e
  são **restauráveis** (botão "Restaurar compra" no paywall).
- **Teste**: só funciona num **build assinado** enviado a uma **faixa de teste**
  (interna) com um **testador de licença** cadastrado — não roda no emulador comum.

**Verificação no servidor (opcional, anti-fraude)** — `supabase/functions/verify-purchase`:
- Por padrão o app grava `profiles.plan` no cliente (simples, ok para MVP, mas
  spoofável). Para validar de verdade, deploie a edge function e ligue `VERIFY_PURCHASES=true`.
- A função valida o *purchase token* na **Google Play Developer API** e grava
  `profiles.plan` com a service role; o cliente para de gravar o plano.
- **Antifraude:** cada `purchaseToken` é vinculado a uma conta em `verified_purchases`
  (migração `0020`); reapresentar o mesmo token em outra conta é recusado (`409`).
- Setup: no Google Cloud vinculado à Play, ative a **Android Publisher API**, crie
  uma **service account** com acesso ao app e guarde a chave:
  `supabase secrets set GOOGLE_SERVICE_ACCOUNT_JSON="$(cat sa.json)"`, depois
  `supabase functions deploy verify-purchase`. (Detalhes no cabeçalho do arquivo.)

</details>

## Assistente de IA — "Pergunte ao SaldoCerto"

Um chat que responde perguntas em linguagem natural sobre suas finanças
(*"quanto gastei com mercado esse mês?"*, *"qual meu saldo?"*, *"neste ritmo,
fecho o mês no vermelho?"*). Arquitetura **MSLR** — a IA **nunca erra um número
porque não faz conta**:

1. **Roteador (IA):** classifica a intenção e extrai os parâmetros da pergunta.
2. **Cálculo (RPCs sob RLS):** as funções `assistant_*` no Postgres (migração
   `0023`) fazem a conta exata — a IA **nunca** toca o banco.
3. **Resposta (template):** o texto pt-BR é montado **em código**, então nenhum
   número financeiro sai para uma LLM (privado e determinístico).

O roteador é uma **cascata de LLMs gratuitas** com fallback: cai para a próxima
quando uma estoura a cota e termina num roteador **por palavra-chave** (sem LLM).
Assim **nunca é cobrado e nunca falha 100%** — `Groq → OpenRouter → palavra-chave`.
Para **economizar token**, o roteador tenta o match por palavra-chave **primeiro**
(0 token nas perguntas comuns) e só chama a LLM nas ambíguas/novas.
O app mostra qual respondeu (*"via …"*) e guarda um **histórico de conversas** por
conta — salvo no dispositivo (offline) e **sincronizado entre aparelhos** via
`assistant_conversations` (RLS, migração `0025`; last-write-wins por conversa).
Código em `lib/features/assistant/`; orquestração na edge function
`supabase/functions/ask/`.

### Onde pegar as API keys (grátis)

Guarde-as **apenas nos secrets da Edge Function** (Supabase → **Edge Functions →
Secrets**) — **nunca** no `.env` do app, pois o roteador roda no servidor:

| Secret | Onde pegar (grátis) | Papel |
|---|---|---|
| `GROQ_API_KEY` | [console.groq.com/keys](https://console.groq.com/keys) | Roteador (rápido, ~14.400 req/dia) |
| `OPENROUTER_API_KEY` | [openrouter.ai/keys](https://openrouter.ai/keys) | Fallback com modelos `:free` — **opcional** |
| `GEMINI_API_KEY` | [aistudio.google.com/apikey](https://aistudio.google.com/apikey) | **Opcional** (persona/embeddings; o free tier pode vir com cota 0) |

Deploy: `supabase functions deploy ask` (depende das migrações `0022` e `0023`).
Sem `OPENROUTER_API_KEY`, a cascata usa só **Groq → palavra-chave** — já funciona.

## Publicar na Play Store (Android)

### Gerar o App Bundle assinado

A Play Store exige **App Bundle** (`.aab`), não APK:

```bash
flutter build appbundle --release
# saída: build/app/outputs/bundle/release/app-release.aab
```

- **Assinatura**: a config lê `android/key.properties` (gitignored) apontando para
  a keystore de release (`android/app/*.keystore`). Sem esse arquivo o build cai
  para a chave de debug (que **não** serve para a Play). Modelo em
  `android/key.properties.example`. **Guarde a keystore e as senhas com cuidado —
  perdê-las impede publicar atualizações** (a menos que use o Play App Signing).
- **R8/minify**: o build de release encolhe e ofusca a camada Android/Java
  (`isMinifyEnabled`/`isShrinkResources`), com regras de keep em
  `android/app/proguard-rules.pro`. O `.aab` universal parece grande porque inclui
  libs nativas de todas as ABIs — a Play entrega bem menos por dispositivo.
- **`.env` no build**: as credenciais (URL + chave **publishable**) são embutidas
  como asset; o `.env` precisa existir na hora do build.
- **Crash reporting (opcional)**: adicione `android/app/google-services.json` (do
  seu projeto Firebase) para ligar o **Crashlytics** — grátis e ilimitado. Sem o
  arquivo, o build funciona e o app só registra erros localmente.

### Checklist antes do primeiro envio

| Item | Onde |
|---|---|
| Migração **`0020`** (e todas anteriores) aplicadas no Supabase + **Advisors sem alertas** | SQL Editor / Advisors |
| **Leaked Password Protection** ativado (Auth → Providers → Email) | Supabase |
| **AdMob**: App ID real no manifest + `ADMOB_BANNER_ID` no `.env` | AdMob + `.env` |
| Produtos **`premium_remove_ads`** (R$ 4,99) e **`premium_pro`** (R$ 9,99), não consumíveis | Play Console → Monetização |
| Crashlytics: `android/app/google-services.json` do projeto Firebase (opcional) | Firebase Console |
| SHA-1 do **Play App Signing** + chave de upload cadastrados no OAuth Android + Supabase | Google Cloud / Supabase (necessário para o **login Google** em produção) |
| **Política de Privacidade** hospedada e no ar (link em `about_screen.dart`) | `docs/privacy-policy.html` via GitHub Pages |
| Formulário **Segurança dos dados** (coleta e-mail + dados financeiros) | Play Console |
| **Classificação de conteúdo** (questionário) e público-alvo | Play Console |
| **Ficha da loja**: título, descrições, screenshots, feature graphic 1024×500, ícone 512×512 | Play Console — rascunhos em [`dev-docs/play-store-listing.md`](dev-docs/play-store-listing.md) |
| Testar o `.aab` numa **faixa de teste interno** antes da produção | Play Console |

> Só o **login com Google** depende do SHA-1 de release; e-mail/senha funciona
> assim que as migrações rodam.

## Versionamento (automático)

Versão gerida por [Release Please](https://github.com/googleapis/release-please) a
partir de **Conventional Commits** — a fonte da verdade é o `version:` do
`pubspec.yaml`:

| Prefixo do commit | Efeito |
|---|---|
| `fix: ...` | patch (x.y.**Z**) |
| `feat: ...` | minor (x.**Y**.0) |
| `feat!:` / `BREAKING CHANGE:` | major (**X**.0.0) |
| `chore:`/`docs:`/`refactor:`/`test:`/`ci:` | não sobe versão |

A cada push no `main`, a action mantém um **"Release PR"** com o bump + `CHANGELOG.md`.
Ao **dar merge** nele, cria a tag `vX.Y.Z` e o GitHub Release. Requer, em
**Settings → Actions → General → Workflow permissions**, "Read and write" + permitir
criar PRs. O app mostra a versão no rodapé do menu lateral (via `package_info_plus`).

### APK do Android no Release

No mesmo workflow, quando uma release é criada, o GitHub Actions **builda o APK
(`flutter build apk --release`) e anexa ao Release** (`SaldoCerto-vX.Y.Z.apk`) para
instalar direto no celular (ative "Fontes desconhecidas" no Android). O APK é assinado
com a chave de debug (bom para uso pessoal; para a Play Store, configure uma chave de
release).

Para o build encontrar a configuração, adicione estes **secrets** do repositório em
**Settings → Secrets and variables → Actions → New repository secret** (são as chaves
**publishable/anon**, não a secret):

| Secret | Valor |
|---|---|
| `SUPABASE_URL` | `https://<seu-ref>.supabase.co` |
| `SUPABASE_ANON_KEY` | `sb_publishable_...` |
| `GOOGLE_WEB_CLIENT_ID` | `...apps.googleusercontent.com` (ou vazio) |
| `ADMOB_BANNER_ID` | ad unit do banner (ou vazio) |

```bash
dart run scripts/gen_version.dart        # gera version.json (metadados de git; gitignored)
dart run scripts/tag_version.dart --push # cria/empurra a tag da versão atual (uso pontual)
```

## Servidores MCP (para agentes de IA — opcional)

Para trabalhar o projeto com um agente de IA (ex.: Claude Code), o `.mcp.json`
configura vários servidores **MCP** rodando **local** via `npx` (requer Node):

| Servidor | Para que serve |
|---|---|
| **supabase** | Inspecionar o banco em **somente leitura** (`--read-only`): schema, dados, **Advisors** (segurança/perf) |
| **dart** | Análise, testes e ferramentas Dart/Flutter |
| **context7** | Documentação atualizada de bibliotecas (Flutter, Riverpod, Supabase…) |
| **github** | Ler/gerenciar issues, PRs e o repositório |
| **playwright** / **puppeteer** / **browsermcp** | Automação de navegador (testes web, screenshots) |
| **filesystem** | Acesso a arquivos do projeto |
| **sequentialthinking** | Raciocínio estruturado em passos |

**Segredos (leia antes):**

- 🔴 Tokens **não** vão no `.env` do app. Aquele `.env` é empacotado como asset
  (`pubspec.yaml`), então um token de admin lá viajaria **dentro do APK**. Os
  segredos de MCP ficam em **`mcp.env`**, gitignored (`*.env`) e **não** asset —
  só na sua máquina. O `.mcp.json` os carrega com `dotenv-cli`.
- ⚠️ Um **Personal Access Token** (Supabase ou GitHub) dá acesso amplo à sua conta.
  Mantenha local e **revogue** no painel quando não precisar mais.

**Setup:**

```bash
cp mcp.env.example mcp.env
# 1. Supabase: gere um token em https://supabase.com/dashboard/account/tokens
# 2. GitHub:   gere um token em https://github.com/settings/tokens
# 3. Cole os dois em mcp.env (SUPABASE_ACCESS_TOKEN=... / GITHUB_PERSONAL_ACCESS_TOKEN=...)
# 4. Reinicie o Claude Code e aprove os servidores MCP (confiança local)
```

## Testes e verificação

```bash
flutter analyze                     # deve ficar zerado antes de commitar
flutter test                        # testes unitários/widget (test/, espelha lib/)
flutter test --coverage             # gera coverage/lcov.info
flutter test integration_test/      # E2E (precisa de device/emulador) — ver integration_test/README.md
flutter build web                   # valida a compilação completa (usa o .env)
```

- **Unitários/widget** em `test/`, organizados espelhando `lib/` (`test/core/<subsistema>/`,
  `test/features/<feature>/`).
- **E2E** em `integration_test/` com o pacote oficial `integration_test`: montam o
  app inteiro (router, temas, i18n). Rodam em emulador no CI (`.github/workflows/e2e.yml`).
- CI (`.github/workflows/ci.yml`): `analyze` + `test --coverage` + `build web` a cada PR/push.

## Documentação

- **`ARCHITECTURE.md`** — arquitetura detalhada (camadas, estado, navegação, dados).
- **`CLAUDE.md`** — convenções e comandos para desenvolvimento.
- **`CHANGELOG.md`** — histórico de versões (gerado pelo Release Please).
- **`dev-docs/play-store-listing.md`** — rascunhos da ficha da Play Store (pt/en/es) + gráficos.
- **`docs/privacy-policy.html`** — política de privacidade (publique via GitHub Pages).
- **`integration_test/README.md`** — como rodar os testes E2E (local, CI, fluxos autenticados).

## Estrutura

```
lib/
├── app/            # MaterialApp, tema, router
├── core/           # supabase, config, logging, formatação, erros, versão, widgets
│   ├── offline/    # espelho SQLite + outbox + sync (offline-first)
│   ├── ads/        # banner AdMob        · purchases/  # in-app purchase
│   ├── security/   # bloqueio biométrico · session/    # scoping por conta
│   └── notifications/ · analytics/ · privacy/
└── features/       # auth, onboarding, budget, transactions, recurring, dashboard, assistant, ...
test/               # unitários/widget (espelha lib/)
integration_test/   # E2E (pacote oficial integration_test)
supabase/
├── migrations/     # SQL do schema + RLS (0001–0023)
└── functions/      # edge functions (verify-purchase, ask)
docs/               # política de privacidade + exclusão de conta (GitHub Pages)
scripts/            # gen_version.dart, tag_version.dart
```
