# Architecture — SaldoCerto

Reference for the app's architecture. For commands and setup, see
`README.md`; for conventions when editing code, see `CLAUDE.md`.

## Overview

SaldoCerto is a Flutter personal-finance app with a **Supabase** backend
(authentication + Postgres with Row Level Security). The user sets a monthly
salary, splits it into budget categories, logs transactions and recurring
bills, and tracks the balance on a dashboard with charts. The default language
is pt-BR; en and es come from the ARB files in `lib/l10n/`.

The app is free and open source: no ads, no in-app purchases, no AI features.

```
┌───────────────────────────── Flutter (client) ────────────────────────────┐
│  UI (widgets/screens)                                                      │
│      │ watch/read (Riverpod)                                               │
│  Controllers (AsyncNotifier)   ← state AsyncValue<T>                       │
│      │                                                                     │
│  Repositories (data/)          ← try/catch → Failure (mapError + logger)   │
│      │ SupabaseClient                                                      │
└──────┼─────────────────────────────────────────────────────────────────────┘
       │ HTTPS (PostgREST + GoTrue)
┌──────▼─────────────────────────── Supabase ───────────────────────────────┐
│  Auth (email/password, Google OAuth) Postgres + RLS (auth.uid() = user_id) │
│  profiles · categories · transactions · recurring_bills · accounts · goals │
│  companies · company_members · company_transactions · … (+ Edge Function)  │
└────────────────────────────────────────────────────────────────────────────┘
```

## Layers (feature-first)

The project is **feature-first**: each feature is a self-contained folder in
`lib/features/<name>/`, and nothing outside it needs to know how it is built.
The target convention has **four layers**, always in this dependency order
(`presentation → application → data → domain`; never the reverse):

```
lib/features/<feature>/
├── domain/            # 1. DOMAIN — what is the data?
│   └── models/        #    plain immutable classes (copyWith, fromMap, toInsert)
├── data/              # 2. DATA — where does the data come from?
│   ├── <x>_repository.dart   # access to Supabase / SQLite / files
│   └── <x>_providers.dart    # dependency injection for the repositories
├── application/       # 3. APPLICATION — the brain and the business rules
│   ├── <x>_controller.dart   # AsyncNotifier: runs the logic and holds the state
│   └── <x>_service.dart      # logic that orchestrates several repositories
└── presentation/      # 4. PRESENTATION — how is the data shown?
    ├── screens/       #    full screens (<x>_screen.dart)
    └── widgets/       #    visual components owned by this feature
```

Rules for each layer:

- **domain/** — simple immutable models (`copyWith` + `fromMap`/`toInsert`/
  `toUpdate`). No freezed/codegen; conversion to/from `Map` is hand-written. It
  doesn't import Flutter or Supabase — it's pure Dart.
- **data/** — a repository wrapping the `SupabaseClient`. It catches low-level
  exceptions and rethrows a `Failure` (via `mapError`), which also logs the root
  cause to the `logger`. Entities with an offline mirror go through the
  `OfflineGateway` (`core/offline/`) instead of talking to PostgREST directly.
- **application/** — Riverpod controllers (`AsyncNotifier`), derived providers
  and services. Business rules live here; it doesn't know about widgets.
- **presentation/** — screens and widgets only. Reads state with `ref.watch(...)`
  and triggers actions on the controller; never calls a repository directly.

Code shared by more than one feature lives in `lib/core/`; the app shell
(theme, routes, `MaterialApp`) in `lib/app/`; translated strings in `lib/l10n/`.

Imports are **absolute** (`package:saldocerto/...`). A relative import encodes
the directory depth, so moving a file means rewriting `../../` in it and in
everything that imports it — that was the real cost of this refactor. An
absolute import survives any folder move untouched.

Two deliberate exceptions to the convention:

- **`data/` has no separate `<x>_providers.dart`.** The repository's DI provider
  is declared in the repository file itself (e.g. `transactionRepositoryProvider`
  in `transactions/data/transaction_repository.dart`), where it already lived.
  The project's `*_providers.dart` files are all **derived state**, so they live
  in `application/`.
- **`domain/` keeps models in `models/`, but keeps at its root** the pure-function
  libraries and registries — `goal_pace.dart`, `competence.dart`,
  `installment_math.dart` (domain math) and `category_icons.dart`,
  `company_logos.dart` (lookup tables). `models/` is only for classes that
  represent data.

Features in the **ports and adapters** style (today only `calculators/`) may add
three optional subfolders, without changing the dependency direction:

- `domain/usecases/` — pure use cases (`final class` with `call()`), injected
  through a `Provider` in `application/` so tests can override them.
- `domain/ports/` — output interfaces (`abstract interface class`) the feature
  needs; `data/` and `presentation/adapters/` implement them.
- `presentation/adapters/` — adapters that cross into another feature through the
  UI (e.g. `ExpenseSheetExportAdapter` opens the transaction sheet pre-filled). The
  feature's screen is the *composition root* that decides which adapters to offer.

### Map of `lib/`

```
lib/
├── main.dart                     # bootstrap: dotenv, intl pt-BR, Crashlytics (if configured), Supabase.initialize
├── app/
│   ├── app.dart                  # MaterialApp.router + theme + locale
│   ├── theme/app_theme.dart      # Material 3, IBM Plex Sans, tokens (colors/spacing)
│   └── router/app_router.dart    # go_router + auth guard
├── l10n/                         # ARB (pt/en/es) + generated AppLocalizations + resolver
├── core/
│   ├── config/                   # env.dart (reads .env with --dart-define fallback), feature_flags.dart
│   ├── error/                    # Failure + mapError (translates + logs)
│   ├── formatting/               # pt-BR formatters (R$, dates), currency, MonthRange
│   ├── logging/app_logger.dart   # central logger (verbose in debug)
│   ├── notifications/            # local reminders (bills, budget)
│   ├── offline/                  # SQLite mirror, outbox, sync engine/controller
│   ├── privacy/                  # privacy mode (hide amounts)
│   ├── security/                 # app lock (biometrics) + LockGate
│   ├── session/                  # user_scoped_prefs, app_context, per-account flags
│   ├── supabase/                 # SupabaseClient and auth-state providers
│   ├── support/                  # bug reports by e-mail (last-crash summary)
│   ├── version/app_version.dart  # version via package_info_plus (source: pubspec)
│   └── widgets/                  # AsyncValueView, state views, MoneyField,
│       ├── animations/           #   MonthSwitcher, AppDrawer, bottom sheets…
│       ├── calendar/             #   shared calendar grid
│       ├── drawer/               #   side menu model (personal + company)
│       └── form_fields/          #   reusable form fields
└── features/
    ├── about/           # "about the app" screen
    ├── accounts/        # accounts and credit cards (+ statements)
    ├── auth/            # sign-in/sign-up, AuthRepository, authController
    ├── budget/          # categories + limits
    ├── calculators/     # grocery and fuel calculators (offline, ports/adapters)
    ├── calendar/        # personal financial calendar
    ├── company/         # 🏢 Company mode (largest feature — see its own section)
    ├── dashboard/       # dashboard: balance, charts, budget progress
    ├── data_management/ # JSON backup export/restore
    ├── goals/           # savings goals + emergency reserve
    ├── help/            # help center (searchable FAQ, feature guide, tutorial replay)
    ├── home/            # HomeGate (onboarding vs shell), MainShell, tutorials
    ├── insights/        # tips and alerts derived from spending
    ├── onboarding/      # first run: salary + starter categories
    ├── profile/         # profile + salary
    ├── recurring/       # recurring bills
    ├── reports/         # reports, trends, annual recap, CSV/PDF
    ├── search/          # global transaction search
    ├── settings/        # preferences: account, appearance, notifications, privacy, region, data
    ├── transactions/    # transactions by month
    └── widget/          # system home-screen widget (balance)
```

### Company mode (`features/company/`)

The largest feature in the app (~37 files). It works as an "app inside the app":
it has its own shell, drawer and navigation (`company_shell.dart`, `company_drawer.dart`,
`mode_switch_button.dart`), and repeats the same layer split with a parallel set
of models and repositories. It's available to every user, with no paid gate.

- **domain/** — `company`, `company_tx`, `company_category`, `company_category_spend`,
  `company_member`, `company_cost_center`, `company_recurring_bill`, `company_tax_rate`,
  `company_dre`, `company_cash_flow`, `company_calendar`, `company_expense_event`.
- **data/** — repositories for companies, categories, transactions, recurring
  bills, cost centers, approvals and tax rates.
- **presentation/** — home, categories, recurring bills, reports/DRE, calendar,
  members, cost centers, approvals and settings screens.

Widgets shared by personal and company mode (calendar, `MoneyLineItem`,
`CategoryProgressBar`, form fields, drawer) live in `core/widgets/` —
**don't duplicate a widget in `company/`** if it already serves both.

## State management (Riverpod 3)

- **Controllers** are `AsyncNotifier<T>` exposed via `AsyncNotifierProvider`.
  Mutations call a private `_reload()` that sets `state = AsyncLoading()` followed
  by `state = await AsyncValue.guard(...)`.
- **Riverpod 3 has no `valueOrNull`.** To read the current data of an async
  provider, use `ref.watch(x).asData?.value` (the pattern across the project).
- **Derived providers** are plain `Provider`s that combine the async providers,
  e.g. `remainingProvider`, `categorySpendProvider`
  (`features/dashboard/application/dashboard_providers.dart`).
- The **selected month** is a `NotifierProvider<SelectedMonth, DateTime>`; the
  transactions controller watches it in `build()`, so changing the month refetches
  automatically.

## Navigation and auth flow

- `app/router/app_router.dart`: go_router guards everything behind auth and
  re-evaluates the redirect on every auth change (a `ValueNotifier` is bumped
  from `authStateChangesProvider`). After sign-in/out the redirect handles
  navigation — screens usually don't `push` by hand.
- `features/home/presentation/screens/home_gate.dart` picks the post-login
  destination: onboarding while `profile.hasSalary` is false, otherwise the
  `MainShell` (bottom nav: Dashboard / Transactions / Budget / Bills, plus a center
  add button). Add/edit forms are **modal bottom sheets** (`show*FormSheet`) and
  dialogs, not routes.

## Data and security (Supabase)

- Schema in `supabase/migrations/`, starting at `0001_init.sql` and applied by
  hand in the SQL Editor (no `supabase db push` is set up).
- Base tables: `profiles`, `categories`, `transactions`, `recurring_bills`,
  plus the ones added by later migrations (accounts/cards, goals, and the whole
  Company mode set). All have **RLS** `auth.uid() = user_id` (profiles use `id`;
  company tables check membership in `company_members`). A trigger
  (`on_auth_user_created`) creates the `profiles` row on sign-up.
- Some old migrations created tables and RPCs for features that have since been
  removed (paid plans, AI assistant). They stay in the repo because they are
  already applied in production; the app no longer uses them.
- Runtime config via `.env` (flutter_dotenv) with a fallback to
  `--dart-define-from-file`. **Only the publishable/anon key** goes into the client;
  the service/secret key never goes into the app or into git.
- **Edge Function** (`supabase/functions/`, Deno): `company-invite-email` sends
  Company mode invites by e-mail through Resend. Its secrets (`RESEND_API_KEY`,
  `INVITE_FROM_EMAIL`) live in **Supabase secrets** — never in the app. Without
  them the invite is still created and the app shows the code.

## Configuration (.env / --dart-define)

`Env` (`core/config/env.dart`) reads the bundled `.env` (an asset) first and falls
back to `--dart-define`. So both `flutter run` and
`flutter run --dart-define-from-file=env.json` work. Keys: `SUPABASE_URL`,
`SUPABASE_ANON_KEY`, `GOOGLE_WEB_CLIENT_ID`.

Firebase is used only for **Crashlytics**. The Gradle plugins are applied only
when `android/app/google-services.json` exists, so a fresh clone builds without
it and just logs errors locally.

## Versioning

Automatic via **Release Please** (`.github/workflows/release-please.yml`) from
Conventional Commits: `feat:` → minor, `fix:` → patch, `feat!:`/`BREAKING` →
major. The action keeps a "Release PR" with the bump in `pubspec.yaml` + `CHANGELOG.md`;
merging it creates the `vX.Y.Z` tag and the GitHub Release. The source of truth for
the version is `version:` in `pubspec.yaml`; the app shows it via `package_info_plus`
(`core/version/app_version.dart`). `scripts/gen_version.dart` writes a `version.json`
(gitignored) with git metadata for builds/CI.

## Tests

- **Unit/widget** tests in `test/`, laid out **to mirror `lib/`**
  (`test/core/<subsystem>/`, `test/features/<feature>/`), with `flutter_test` +
  `mocktail`: formatting (`Formatters`), budget rules (`CategorySpend`), goals,
  accounts, multi-account isolation, notifications, app lock, the
  `AuthController` (repository mocked via `ProviderContainer` + override) and the
  offline mirror (in-memory SQLite via `sqflite_common_ffi`).
- **E2E** in `integration_test/` with the official `integration_test` package: they
  mount the whole tree (router, themes, i18n). The signed-out boot is deterministic
  (it mocks the `SupabaseClient`); signed-in flows point at a test Supabase. They
  run on an Android emulator in CI (`.github/workflows/e2e.yml`).
- Repositories that only chain calls on the `SupabaseClient` are covered by E2E +
  manual checks, not by unit tests.
