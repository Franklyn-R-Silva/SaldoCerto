# E2E tests (integration_test)

End-to-end tests using Flutter's **official** `integration_test` package
(the same `flutter_test`/`WidgetTester`, but mounting the whole app). Unlike
the tests in `test/` (isolated unit/widget tests), these exercise the real tree:
`MaterialApp.router`, go_router, `LockGate`, themes and i18n together.

## Running

They need a connected **device or emulator** (`integration_test` builds and
installs the app; it does not run under plain `flutter test` without a device):

```bash
flutter devices                          # check that a device is available
flutter test integration_test/           # run all
flutter test integration_test/app_boot_test.dart   # a single file
```

In CI, an Android emulator is provisioned by the `.github/workflows/e2e.yml` workflow.

## Determinism (no backend)

`app_boot_test.dart` **mocks the `SupabaseClient`** (null session) and overrides
`supabaseClientProvider`, so it checks the signed-out user's path to the login
screen with no network and no Supabase project. It is the template for new
scenarios that do not depend on real data.

## Flows that need a real session

For E2E of signed-in flows (add an expense → see the balance, budget, goals),
point to a **test Supabase project** and inject the config:

```bash
flutter test integration_test/ \
  --dart-define=SUPABASE_URL=... \
  --dart-define=SUPABASE_ANON_KEY=...
```

Use a dedicated test account and clean up the data in `tearDown` (respecting
multi-account isolation; see CLAUDE.md). Never use the `service_role` key.
