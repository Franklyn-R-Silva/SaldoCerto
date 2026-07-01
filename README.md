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
uma camada `core` compartilhada. Veja `CLAUDE.md` para o mapa completo.

## Pré-requisitos

- Flutter SDK instalado (`flutter doctor`)
- Um projeto Supabase

## Configuração

### 1. Variáveis de ambiente

Os segredos são passados em tempo de execução — **nunca** ficam no código nem no git.

```bash
cp env.example.json env.json
```

Edite `env.json` com os valores do seu projeto Supabase (Settings → API):

```json
{
  "SUPABASE_URL": "https://<seu-ref>.supabase.co",
  "SUPABASE_ANON_KEY": "sb_publishable_...",   // chave PUBLICÁVEL (anon), nunca a secret
  "GOOGLE_WEB_CLIENT_ID": ""                    // opcional (login Google)
}
```

> ⚠️ **Segurança:** use apenas a chave **publishable/anon**. A `service_role` /
> `secret` key jamais deve ir para o app ou para o git. `env.json` está no
> `.gitignore`.

### 2. Banco de dados (rode uma vez)

No painel do Supabase → **SQL Editor** → New query, cole e execute o conteúdo de:

```
supabase/migrations/0001_init.sql
```

Isso cria as tabelas (`profiles`, `categories`, `transactions`, `recurring_bills`),
ativa **RLS** (cada usuário só vê seus dados) e o trigger que cria o perfil no cadastro.

### 3. Rodar

```bash
flutter pub get
flutter run --dart-define-from-file=env.json
```

## Login com Google (opcional)

O login por e-mail/senha funciona assim que a migração roda. Para habilitar o Google:

1. No **Google Cloud Console**, crie credenciais OAuth (Web + Android com o SHA-1 do app).
2. No **Supabase → Authentication → Providers → Google**, habilite e informe o Client ID/Secret.
3. Em **Authentication → URL Configuration**, adicione o redirect
   `com.franklyn.saldocerto://login-callback` (já registrado no `AndroidManifest.xml`).
4. Preencha `GOOGLE_WEB_CLIENT_ID` no `env.json`. O botão do Google só aparece quando
   esse valor está definido.

## Testes e verificação

```bash
flutter analyze
flutter test
flutter build web --dart-define-from-file=env.json   # valida a compilação completa
```

## Estrutura

```
lib/
├── app/            # MaterialApp, tema, router
├── core/           # supabase, formatação, erros, widgets compartilhados
└── features/       # auth, onboarding, budget, transactions, recurring, dashboard, ...
supabase/migrations # SQL do schema + RLS
```
