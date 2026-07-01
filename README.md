# SaldoCerto

App Flutter para organizar sua vida financeira a partir do salário: você define
sua renda mensal, distribui em categorias de orçamento, registra despesas e contas
fixas, e acompanha quanto ainda sobra ("saldo certo") em um painel com gráficos.

Backend: **Supabase** (auth + Postgres com RLS). UI em **pt-BR**.

## Stack

- Flutter 3.44+ / Dart 3.12+
- **Riverpod** (`flutter_riverpod`) para estado
- **go_router** para navegação (com guard de autenticação)
- **supabase_flutter** (auth por e-mail/senha + Google, dados via PostgREST)
- **fl_chart** para o gráfico de gastos, **google_fonts** (IBM Plex Sans), **intl** (pt-BR)

## Arquitetura

Organização por feature (`lib/features/<feature>/{data,domain,presentation}`) com
uma camada `core` compartilhada, estado com Riverpod e repositórios sobre o
Supabase. Veja **`ARCHITECTURE.md`** para o mapa completo e `CLAUDE.md` para as
convenções de código.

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
```

Com isso você roda só com `flutter run` (o `.env` é lido via `flutter_dotenv`).

**Opção B — `--dart-define-from-file`.** Copie `env.example.json` → `env.json` e
passe `--dart-define-from-file=env.json` ao rodar/buildar. Útil em CI.

> ⚠️ **Segurança:** use apenas a chave **publishable/anon**. A `service_role` /
> `secret` key jamais deve ir para o app ou para o git. `.env` e `env.json` estão
> no `.gitignore`.

### 2. Banco de dados (rode uma vez)

No painel do Supabase → **SQL Editor** → New query, cole e execute **na ordem** o
conteúdo de:

```
supabase/migrations/0001_init.sql   # tabelas base + RLS + trigger de perfil
supabase/migrations/0002_installments_and_goals.sql   # parcelas + metas de economia
supabase/migrations/0003_recurring_period.sql   # contas fixas por período
supabase/migrations/0004_accounts.sql   # contas/carteiras + cartões
```

A `0001` cria as tabelas (`profiles`, `categories`, `transactions`, `recurring_bills`),
ativa **RLS** e o trigger que cria o perfil no cadastro. A `0002` adiciona as colunas de
parcelamento em `transactions` e a tabela `savings_goals` (metas). A `0003` adiciona
`start_month`/`total_months` em `recurring_bills` (contas fixas permanentes ou por período).
Rode as três, em ordem, antes de usar o app.

### 3. Rodar

```bash
flutter pub get
flutter run                                   # usa o .env (Opção A)
# ou, no navegador com porta fixa (para testar o login Google no web):
flutter run -d chrome --web-port=8080
# ou com a Opção B:
flutter run --dart-define-from-file=env.json
```

## Login com Google (opcional)

O login por e-mail/senha funciona assim que a migração roda. O Google usa **sign-in
nativo no celular** (seletor de contas do Android, sem navegador, via `google_sign_in` +
`signInWithIdToken`) e **OAuth por navegador na web**. Para habilitar:

1. No **Google Cloud Console**, crie **dois** clientes OAuth:
   - **Aplicativo da Web** (gera o **Client Secret** `GOCSPX-...`). Em **URIs de
     redirecionamento autorizados**, adicione `https://<seu-ref>.supabase.co/auth/v1/callback`;
     para testar no Chrome, adicione `http://localhost:8080` em **Origens JavaScript
     autorizadas**.
   - **Android**, com o **package** `com.franklyn.saldocerto` e o **SHA-1** do app
     (`keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey
     -storepass android`). Para release/Play Store, adicione depois o SHA-1 da chave de release.
2. No **Supabase → Authentication → Providers → Google**: habilite, informe o **Client ID
   e o Client Secret do cliente Web**, e **ative "Skip nonce checks"** (o fluxo nativo não
   envia nonce — sem isso o login no celular pode falhar).
3. Preencha `GOOGLE_WEB_CLIENT_ID` no `.env` com o **Client ID do cliente Web** (usado como
   `serverClientId` no Android). O botão do Google só aparece quando esse valor está definido.
4. Para o login Google **na web**, adicione `http://localhost:8080` em
   **Authentication → URL Configuration → Redirect URLs** e rode com `--web-port=8080`.

> No **celular** abre a folha nativa de contas (nenhum navegador). Na **web**, o retorno é
> pela origem `http://localhost:8080`.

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

```bash
dart run scripts/gen_version.dart        # gera version.json (metadados de git; gitignored)
dart run scripts/tag_version.dart --push # cria/empurra a tag da versão atual (uso pontual)
```

## Testes e verificação

```bash
flutter analyze
flutter test
flutter build web       # valida a compilação completa (usa o .env)
```

## Documentação

- **`ARCHITECTURE.md`** — arquitetura detalhada (camadas, estado, navegação, dados).
- **`CLAUDE.md`** — convenções e comandos para desenvolvimento.
- **`CHANGELOG.md`** — histórico de versões (gerado pelo Release Please).

## Estrutura

```
lib/
├── app/            # MaterialApp, tema, router
├── core/           # supabase, config, logging, formatação, erros, versão, widgets
└── features/       # auth, onboarding, budget, transactions, recurring, dashboard, ...
supabase/migrations # SQL do schema + RLS
scripts/            # gen_version.dart, tag_version.dart
```
