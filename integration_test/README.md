# Testes E2E (integration_test)

Testes end-to-end usando o pacote **oficial** do Flutter, `integration_test`
(o mesmo `flutter_test`/`WidgetTester`, mas montando o app inteiro). Diferente
dos testes de `test/` (unitários/widget isolados), estes exercem a árvore real:
`MaterialApp.router`, go_router, `LockGate`, temas e i18n juntos.

## Rodar

Precisam de um **dispositivo ou emulador** conectado (o `integration_test`
compila e instala o app; não roda no `flutter test` puro sem device):

```bash
flutter devices                          # confirme que há um device
flutter test integration_test/           # roda todos
flutter test integration_test/app_boot_test.dart   # um arquivo
```

No CI, um emulador Android é provisionado pelo workflow `.github/workflows/e2e.yml`.

## Determinismo (sem backend)

`app_boot_test.dart` **mocka o `SupabaseClient`** (sessão nula) e sobrescreve
`supabaseClientProvider`, então valida o caminho do usuário deslogado até a tela
de login sem rede nem projeto Supabase. É o modelo para novos cenários que não
dependem de dados reais.

## Fluxos que exigem sessão real

Para E2E de fluxos autenticados (lançar despesa → ver saldo, orçamento, metas),
aponte para um **projeto Supabase de teste** e injete a config:

```bash
flutter test integration_test/ \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...
```

Use uma conta de teste dedicada e limpe os dados no `tearDown` (respeitando o
isolamento multi-conta — ver CLAUDE.md). Nunca use a chave `service_role`.
