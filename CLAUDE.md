# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

SaldoCerto — a Flutter (Dart) personal-finance app. A user sets a monthly salary,
splits it into custom budget categories, logs expenses and recurring bills, and sees
the remaining balance ("saldo") on a dashboard with a spending chart. Backend is
Supabase (auth + Postgres with Row Level Security). All user-facing copy is pt-BR.

## Commands

```bash
flutter pub get
flutter run                                         # run on device/emulator (reads .env)
flutter run -d chrome --web-port=8080               # web with fixed port (Google OAuth test)
flutter build web                                   # fastest full-tree compile check
flutter analyze                                     # must be clean before committing
flutter test                                        # all unit tests
flutter test test/features/auth/auth_controller_test.dart   # a single test file
flutter test --name "over budget"                   # a single test by name
dart run scripts/gen_version.dart                   # write version.json (git metadata)
```

Config is read at runtime by `Env` (`core/config/env.dart`): from a bundled `.env`
first (via flutter_dotenv), falling back to `--dart-define`. So both `flutter run`
and `flutter run --dart-define-from-file=env.json` work. `.env` and `env.json` are
gitignored — copy `.env.example` → `.env` (or `env.example.json` → `env.json`) and
fill in the Supabase URL + **publishable/anon** key. Without config, the app shows a
"Configuração ausente" screen (see `main.dart`) instead of crashing.

Note: `.env` is declared as an asset in `pubspec.yaml`, so it must exist at build
time (copy from `.env.example`); a fresh clone without it fails the asset bundling.

## Secrets — hard rules

- The app uses ONLY the Supabase **publishable/anon** key (`sb_publishable_...`),
  passed via `env.json`. RLS protects the data.
- NEVER put the `service_role` / secret key in the app or in git. Never hardcode any
  key in Dart. `.gitignore` already excludes `env.json`, `*.keystore`, `key.properties`,
  `google-services.json`.

## Database

Schema lives in `supabase/migrations/0001_init.sql` and is applied manually in the
Supabase SQL Editor (there is no `supabase db push` wired up). Tables: `profiles`,
`categories`, `transactions`, `recurring_bills`. Every table has RLS with
`auth.uid() = user_id` (profiles use `id`). A trigger (`on_auth_user_created`)
auto-creates a `profiles` row on signup. If you add columns, update both the SQL and
the matching `fromMap`/`toInsert`/`toUpdate` in the relevant `domain/` model.

## Architecture

Feature-first. Each feature under `lib/features/<name>/` has up to three layers:

- `domain/` — plain immutable models (`copyWith` + `fromMap`/`toInsert`; no freezed/codegen).
- `data/` — a repository wrapping the Supabase client. Repositories catch low-level
  errors and rethrow a `Failure` via `mapError` (`core/error/`).
- `presentation/` — Riverpod controllers + screens/widgets.

Shared code is in `lib/core/` (supabase client providers, `Formatters` for pt-BR
money/date, error types, shared widgets) and `lib/app/` (`MaterialApp.router`, theme,
router).

### State management (Riverpod 3 — note the version)

- Controllers are `AsyncNotifier<T>` exposed via `AsyncNotifierProvider`; mutations call
  a private `_reload()` that sets `AsyncLoading` then `AsyncValue.guard(...)`.
- **Riverpod 3 has no `valueOrNull`.** Read a provider's current data with
  `ref.watch(x).asData?.value` (used throughout — keep this pattern).
- Derived/computed values are plain `Provider`s that read `asData?.value` of the
  async providers (see `features/dashboard/presentation/dashboard_providers.dart`:
  `totalSpentProvider`, `remainingProvider`, `categorySpendProvider`).
- The selected month is a `NotifierProvider<SelectedMonth, DateTime>`
  (`transactions/presentation/transactions_controller.dart`); the transactions
  controller `build()` watches it, so changing the month refetches automatically.

### Navigation & auth flow

- `app/router/app_router.dart`: go_router guards everything behind auth. It rebuilds
  on auth changes via a `ValueNotifier` bumped from `authStateChangesProvider`.
  After sign-in/out the redirect handles navigation — screens generally don't push routes.
- `features/home/presentation/home_gate.dart` decides the post-login destination:
  onboarding until `profile.hasSalary`, otherwise `MainShell` (bottom-nav with
  Dashboard / Transactions / Budget / Recurring). Add/edit flows are modal bottom
  sheets (`show*FormSheet`) and dialogs, not routes.

## Conventions

- Money input/parsing goes through `MoneyField` + `Formatters.parseAmount` (pt-BR:
  `.` thousands, `,` decimal). Display via `Formatters.money/monthYear/date`.
- Category colors are stored as ARGB ints (`color bigint` in SQL); icons as stable
  string keys resolved by `CategoryIcons.resolve` — never persist raw `IconData`.
- Every screen renders loading/empty/error via `core/widgets/` (`AsyncValueView`,
  `LoadingView`, `ErrorView`, `EmptyView`); reuse these instead of ad-hoc spinners.
- Semantic colors: `AppColors.income` (green), `AppColors.expense` (red),
  `AppColors.warning` (amber) from `app/theme/app_theme.dart`. Spacing via `AppSpacing`.
- Keep analyze at zero issues (repo uses `flutter_lints`). Note the wildcard-param
  lint: use `(_, _)` for unused two-arg callbacks, not `(_, __)`; and `await` (or
  `unawaited`) futures inside async callbacks (`unawaited_futures`).
- **Logging:** use `log` from `core/logging/app_logger.dart` (the `logger` package),
  never `print`. `mapError` already logs the root cause of every `Failure`, so
  repositories don't need extra logging. Logger is verbose in debug, warnings+ only
  in release.
- **Bottom-sheet forms** (`show*FormSheet`, add-transaction) wrap their content in a
  `SingleChildScrollView` with `EdgeInsets.fromLTRB(..., viewInsets.bottom)` so the
  keyboard never overflows them. Keep this when adding fields.

## Versioning

Automatic via **Release Please** (`.github/workflows/release-please.yml`) driven by
**Conventional Commits**: `feat:` → minor, `fix:` → patch, `feat!:`/`BREAKING CHANGE:`
→ major; `chore/docs/refactor/test/ci` don't bump. Source of truth is `version:` in
`pubspec.yaml` — never hardcode a version. The app displays it via `package_info_plus`
(`core/version/app_version.dart`, shown in the dashboard footer). `CHANGELOG.md` is
written by Release Please — don't edit by hand. `scripts/gen_version.dart` emits a
gitignored `version.json` (git metadata) for builds/CI. Because bumps are commit-driven,
**write commits in Conventional Commit format.**

## Google sign-in

Platform-split in `AuthRepository.signInWithGoogle`:
- **Web** → `signInWithOAuth(OAuthProvider.google)` (browser redirect to origin).
- **Mobile** → native `google_sign_in` (`GoogleSignIn.instance.initialize(serverClientId:
  Env.googleWebClientId)` → `authenticate()` → `signInWithIdToken`). No browser; the
  native account sheet is shown. User-cancel (`GoogleSignInExceptionCode.canceled`) is
  swallowed, not surfaced as an error.

Requires manual config: a Web OAuth client (ID+secret in Supabase) and an Android OAuth
client with the app SHA-1, plus **"Skip nonce checks"** enabled in the Supabase Google
provider (native flow sends no nonce). The button only shows when `GOOGLE_WEB_CLIENT_ID`
is set. Email/password needs no extra setup.
