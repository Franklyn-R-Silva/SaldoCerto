# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

SaldoCerto — a Flutter (Dart) personal-finance app. A user sets a monthly salary,
splits it into custom budget categories, logs expenses and recurring bills, and sees
the remaining balance ("saldo") on a dashboard with a spending chart. Backend is
Supabase (auth + Postgres with Row Level Security). User-facing copy is written in
pt-BR (the source ARB) with English and Spanish translations in `lib/l10n/`. The app
is free and open source: no ads, no in-app purchases, no AI features. It also has a
Company mode (`features/company/`), free for everyone.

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
dart run tidy_imports                               # sort/group imports + pubspec deps (CI fails if unsorted)
dart run tidy_imports --report                      # import graph: cycles, dead files, feature coupling
```

Config is read at runtime by `Env` (`core/config/env.dart`): from a bundled `.env`
first (via flutter_dotenv), falling back to `--dart-define`. So both `flutter run`
and `flutter run --dart-define-from-file=env.json` work. `.env` and `env.json` are
gitignored — copy `.env.example` → `.env` (or `env.example.json` → `env.json`) and
fill in the Supabase URL + **publishable/anon** key. Without config, the app shows a
"missing configuration" screen (see `main.dart`) instead of crashing.

Note: `.env` is declared as an asset in `pubspec.yaml`, so it must exist at build
time (copy from `.env.example`); a fresh clone without it fails the asset bundling.

## Secrets — hard rules

- The app uses ONLY the Supabase **publishable/anon** key (`sb_publishable_...`),
  passed via `.env` (or `env.json`). RLS protects the data.
- NEVER put the `service_role` / secret key in the app or in git. Never hardcode any
  key in Dart. `.gitignore` already excludes `.env`, `env.json`, `*.keystore`,
  `key.properties`, `google-services.json`.
- Firebase is used only for Crashlytics, enabled when `android/app/google-services.json`
  exists. The one edge function (`supabase/functions/company-invite-email`) keeps its
  keys in Supabase secrets, never in the app.

## Database

Schema lives in `supabase/migrations/` (`0001_init.sql` onward), applied manually and
in order in the Supabase SQL Editor (there is no `supabase db push` wired up). Base
tables: `profiles`, `categories`, `transactions`, `recurring_bills`, plus accounts,
goals and the Company mode tables from later migrations. Every table has RLS with
`auth.uid() = user_id` (profiles use `id`; company tables check `company_members`).
Some old migrations belong to removed features (paid plans, AI assistant); they stay
because they are already applied in production — don't build on them. A trigger (`on_auth_user_created`)
auto-creates a `profiles` row on signup. If you add columns, update both the SQL and
the matching `fromMap`/`toInsert`/`toUpdate` in the relevant `domain/` model.

## Architecture

Feature-first. Each feature under `lib/features/<name>/` has up to four layers.
The dependency direction is always `presentation → application → data → domain`,
never the reverse. See `ARCHITECTURE.md` for the full rationale.

- `domain/models/` — plain immutable models (`copyWith` + `fromMap`/`toInsert`; no
  freezed/codegen). Pure Dart: no Flutter, no Supabase. Pure-function libraries and
  lookup registries (`goal_pace.dart`, `installment_math.dart`, `competence.dart`,
  `category_icons.dart`, `company_logos.dart`) stay at the root of `domain/`.
- `data/` — a repository wrapping the Supabase client. Repositories catch low-level
  errors and rethrow a `Failure` via `mapError` (`core/error/`). The repository's own
  DI provider is declared in the same file (e.g. `transactionRepositoryProvider`).
- `application/` — Riverpod controllers (`AsyncNotifier`), derived providers and
  services. This is where business logic lives; it must not import widgets.
- `presentation/screens/` and `presentation/widgets/` — UI only. Reads state via
  `ref.watch(...)` and calls the controller; never calls a repository directly.

**Put new files in the right layer.** A `*_controller.dart` / `*_providers.dart` /
`*_view_prefs.dart` belongs in `application/`, a `*_screen.dart` in
`presentation/screens/`, and every other widget (sheets, dialogs, cards) in
`presentation/widgets/`.

Shared code is in `lib/core/` (supabase client providers, `Formatters` for pt-BR
money/date, error types, shared widgets) and `lib/app/` (`MaterialApp.router`, theme,
router).

### State management (Riverpod 3 — note the version)

- Controllers are `AsyncNotifier<T>` exposed via `AsyncNotifierProvider`; mutations call
  a private `_reload()` that sets `AsyncLoading` then `AsyncValue.guard(...)`.
- **Riverpod 3 has no `valueOrNull`.** Read a provider's current data with
  `ref.watch(x).asData?.value` (used throughout — keep this pattern).
- Derived/computed values are plain `Provider`s that read `asData?.value` of the
  async providers (see `features/dashboard/application/dashboard_providers.dart`:
  `totalSpentProvider`, `remainingProvider`, `categorySpendProvider`).
- The selected month is a `NotifierProvider<SelectedMonth, DateTime>`
  (`transactions/application/transactions_controller.dart`); the transactions
  controller `build()` watches it, so changing the month refetches automatically.

### Navigation & auth flow

- `app/router/app_router.dart`: go_router guards everything behind auth. It rebuilds
  on auth changes via a `ValueNotifier` bumped from `authStateChangesProvider`.
  After sign-in/out the redirect handles navigation — screens generally don't push routes.
- `features/home/presentation/screens/home_gate.dart` decides the post-login destination:
  onboarding until `profile.hasSalary`, otherwise `MainShell` (bottom-nav with
  Dashboard / Transactions / Budget / Recurring). Add/edit flows are modal bottom
  sheets (`show*FormSheet`) and dialogs, not routes.

### Account isolation (multi-account on one device)

Two accounts can sign in on the same device (log out → log in as someone else).
Data from one account must NEVER bleed into another. There is no page reload to
save you: the `ProviderScope` and every non-`autoDispose` provider survive a
sign-out, so any per-account state that isn't explicitly re-keyed on the account
change carries over. This has caused real "the two accounts got mixed" bugs.
The rules, when adding ANY new provider or persisted state:

- **Server-backed controllers must re-key on the account.** A data
  `AsyncNotifier`/`FutureProvider` (transactions, categories, goals, profile…)
  MUST `ref.watch(authUserIdProvider)` (or `currentUserProvider.select((u) => u?.id)`)
  in `build()`, so it refetches when the signed-in id changes. RLS scopes the
  *server* query, but the in-memory cache is not scoped for free.
- **In-memory UI state must reset on the account.** Notifiers holding view state
  (selected month, search text, filters, tutorial flags) also `ref.watch(authUserIdProvider)`
  in `build()` so they fall back to defaults for the next account instead of
  keeping the previous user's selection.
- **Device-local persistence (`SharedPreferences`) MUST be user-scoped.** A fixed
  key is one store shared by every account on the device — that is a direct leak
  (it's exactly how quick-entry favorites, the emergency-reserve goal id, and the
  50/30/20 prompt flag bled across accounts). Build the key with
  `userScopedKey(base, ref.watch(authUserIdProvider))`
  (`core/session/user_scoped_prefs.dart`); it returns `null` when signed out, which
  means "load/persist nothing". Re-watch the id in `build()` so the key follows the
  account, and guard late async loads (`if (_key != key) return;`) so a slow read
  can't clobber a newer account. Genuinely device-wide prefs (theme, accent, locale,
  the app-lock flag) are the deliberate exception — they stay un-scoped.
- **The offline SQLite mirror is wiped on sign-out and that wipe is ordered before
  the next sign-in's pull.** `core/offline/sync_controller.dart` wipes `records` +
  `outbox` on `signedOut` and the sign-in path (`_syncAfterWipe`) awaits that wipe
  before pulling, so a fast log-out → log-in can't pull the new account into the old
  account's cache or replay its outbox. Keep this ordering if you touch the sync
  lifecycle. Mirror rows are scoped by `user_id`; the outbox is not, which is why
  the wipe must fully drain it before another account syncs.

When adding a feature that stores anything per user, ask "what does account B see
right after account A used this on the same device?" — the answer must be "nothing
of A's."

## Conventions

- **Imports are absolute (`package:saldocerto/...`), not relative.** The whole tree
  was converted when the 4-layer refactor landed: relative imports encode directory
  depth, so every file move rewrites `../../` in both the moved file and everything
  importing it. Absolute imports survive moves untouched — keep them.
- **Imports are sorted by `tidy_imports`** (config: the `tidy_imports:` block of
  `pubspec.yaml`) into `// Dart imports:` / `// Flutter imports:` /
  `// Package imports:` / `// Project imports:` groups. Run `dart run tidy_imports`
  after adding imports — CI runs it with `--exit-if-changed`. Don't add new import
  cycles: `--report` lists the known ones.
- Money input/parsing goes through `MoneyField` + `Formatters.parseAmount` (pt-BR:
  `.` thousands, `,` decimal). Display via `Formatters.money/monthYear/date`.
- Category colors are stored as ARGB ints (`color bigint` in SQL); icons as stable
  string keys resolved by `CategoryIcons.resolve` — never persist raw `IconData`.
- Every screen renders loading/empty/error via `core/widgets/` (`AsyncValueView`,
  `LoadingView`, `ErrorView`, `EmptyView`); reuse these instead of ad-hoc spinners.
- Semantic colors: `AppColors.income` (green), `AppColors.expense` (red),
  `AppColors.warning` (amber) from `app/theme/app_theme.dart`. Spacing via `AppSpacing`.
- Keep analyze at zero issues (repo uses `flutter_lints` + a strict
  `analysis_options.yaml`). Note the wildcard-param lint: use `(_, _)` for unused
  two-arg callbacks, not `(_, __)`; and `await` (or `unawaited`) futures inside
  async callbacks (`unawaited_futures`).
- **Avoid the `!` bang operator** (not lint-enforced): prefer `?.`, `??`, an early
  `if (x == null) return ...` guard, or a Dart 3 `switch`/pattern. Reserve `!` only
  where null is a genuine programming error and crashing is the correct behavior.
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
(`core/version/app_version.dart`, shown in the drawer footer and the About screen). `CHANGELOG.md` is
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
