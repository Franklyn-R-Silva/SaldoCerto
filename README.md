<div align="center">

  <img src="assets/images/saldocerto_logo.png" alt="SaldoCerto logo" width="140" />

  <h1>SaldoCerto</h1>

  <p>
    A free, open-source personal finance app built with Flutter and Supabase.<br />
    Set your salary, split it into budgets, log what you spend, and always know
    how much is really left this month.
  </p>

  <p>
    <a href="https://github.com/Franklyn-R-Silva/SaldoCerto/actions/workflows/ci.yml"><img src="https://github.com/Franklyn-R-Silva/SaldoCerto/actions/workflows/ci.yml/badge.svg" alt="CI" /></a>
    <a href="LICENSE"><img src="https://img.shields.io/badge/License-MIT-blue.svg" alt="License: MIT" /></a>
    <img src="https://img.shields.io/badge/Flutter-3.47-02569B?logo=flutter&logoColor=white" alt="Flutter 3.47" />
    <img src="https://img.shields.io/badge/Supabase-3FCF8E?logo=supabase&logoColor=white" alt="Supabase" />
  </p>

  <p><b>No ads. No in-app purchases. No tracking.</b></p>

</div>

## Features

- **Month balance up front**: salary + income − expenses − bills, plus how much
  you can safely spend today.
- **Budgets by category** with limits, colors and icons, an over-budget alert and
  an optional 50/30/20 method.
- **Bills and recurring income** with reminders before the due date.
- **Installments and credit cards**: split a purchase and see each installment in
  the month its card statement is due.
- **Wallets, cards and transfers** that don't inflate your spending.
- **Savings goals** with a target date and a suggested monthly deposit.
- **Reports, charts, a financial calendar and insights** about your habits, with
  CSV/PDF export.
- **Company mode**: a separate space for a small business, with members and roles,
  cost centers, expense approval, taxes and invites.
- **Works offline**: everything is saved locally and synced when you're back online.
- **Privacy**: biometric lock, a private mode that hides amounts, and full account
  deletion from inside the app.
- **Home-screen widget** (Android) and calculators for fuel and supermarket prices.
- Available in **Brazilian Portuguese, English and Spanish**.

## Tech stack

| | |
|---|---|
| App | Flutter, Dart, Material 3 |
| State and navigation | Riverpod 3, go_router |
| Backend | Supabase: Auth, Postgres with Row Level Security, Storage, one Edge Function |
| Offline | SQLite mirror (`sqflite`) + a mutation outbox |
| Crash reports | Firebase Crashlytics (optional) |
| Charts and fonts | fl_chart, google_fonts |

The code is feature-first, with four layers per feature
(`presentation → application → data → domain`). See
[ARCHITECTURE.md](ARCHITECTURE.md) for the details.

## Getting started

### Prerequisites

- Flutter 3.47 or newer (`flutter --version`)
- A free [Supabase](https://supabase.com) project
- An Android device/emulator, or Chrome for the web build

### 1. Install

```bash
git clone https://github.com/Franklyn-R-Silva/SaldoCerto.git
cd SaldoCerto
flutter pub get
```

### 2. Create the database

In your Supabase project, open the **SQL Editor** and run every file in
[`supabase/migrations/`](supabase/migrations) **in order** (`0001` → latest).
They create the tables, the Row Level Security policies, the RPCs and the
trigger that creates a profile on sign-up. Some old migrations belong to
features that were removed; run them anyway, later files build on them.

After that, check **Advisors** in the Supabase dashboard for warnings.

### 3. Configure

```bash
cp .env.example .env
```

```dotenv
SUPABASE_URL=https://<your-project-ref>.supabase.co
SUPABASE_ANON_KEY=sb_publishable_...                  # the publishable (anon) key only
GOOGLE_WEB_CLIENT_ID=...apps.googleusercontent.com    # optional, enables Google sign-in
```

> [!IMPORTANT]
> Only ever use the **publishable/anon** key. Row Level Security protects the
> data. Never put the `service_role`/secret key in the app or in git.

`.env` is bundled as an asset, so it must exist before you build, and changes need
a rebuild (not a hot reload). You can also pass the same keys with
`--dart-define-from-file=env.json`.

### 4. Run

```bash
flutter run                                # Android device/emulator
flutter run -d chrome --web-port=8080      # web (online only, no offline mirror)
```

Without a valid configuration the app shows a "missing configuration" screen
instead of crashing.

## Optional setup

<details>
<summary><b>Google sign-in</b></summary>

Email/password works right after the migrations. Google sign-in uses the native
account picker on Android (`google_sign_in` + `signInWithIdToken`) and OAuth in the
browser on web. You need **two** OAuth clients in the
[Google Cloud Console](https://console.cloud.google.com/apis/credentials):

| Client | Purpose | Where its ID goes |
|---|---|---|
| **Web application** | Issues the ID token Supabase accepts | `GOOGLE_WEB_CLIENT_ID` in `.env`, and Client ID + Secret in Supabase |
| **Android** | Trusts the app by package + SHA-1 | Only in the Console |

1. Web client: add `https://<your-project-ref>.supabase.co/auth/v1/callback` as a
   redirect URI (and `http://localhost:8080` as a JavaScript origin for web).
2. Android client: package `com.franklyn.saldocerto` and the SHA-1 of the key that
   signs your build. For debug builds, every computer has its own
   `~/.android/debug.keystore`, so register each machine's SHA-1:
   ```bash
   keytool -list -v -keystore ~/.android/debug.keystore \
     -alias androiddebugkey -storepass android -keypass android
   ```
   A missing SHA-1 shows up as `[16] Account reauth failed`. For Play Store builds,
   add the Play App Signing SHA-1.
3. Supabase → **Authentication → Providers → Google**: enable it, paste the Web
   client's ID and secret, and turn on **Skip nonce checks** (the native flow sends
   no nonce).
4. Set `GOOGLE_WEB_CLIENT_ID` to the **Web** client ID, even on Android. The Google
   button only appears when it is set.

</details>

<details>
<summary><b>Crash reports (Firebase Crashlytics)</b></summary>

Put `android/app/google-services.json` from your Firebase project in place and
rebuild. Without it the app works the same and only logs errors locally. The web
build never uses Firebase.

</details>

<details>
<summary><b>Company invite e-mails</b></summary>

Invites always produce a code you can share by hand. To also send them by e-mail,
deploy the Edge Function and set its secrets (it uses [Resend](https://resend.com)):

```bash
supabase secrets set RESEND_API_KEY=re_... INVITE_FROM_EMAIL="SaldoCerto <invites@your-domain.com>"
supabase functions deploy company-invite-email
```

</details>

## Development

```bash
flutter analyze                      # must stay at zero issues
flutter test                         # unit and widget tests
flutter test integration_test/       # end-to-end tests (needs a device), see integration_test/README.md
dart run tidy_imports                # sort imports (CI fails if they're unsorted)
dart run tidy_imports --report       # import graph: cycles, dead files, coupling
flutter gen-l10n                     # regenerate translations after editing lib/l10n/*.arb
```

- UI text lives in `lib/l10n/app_pt.arb` (the template) with `app_en.arb` and
  `app_es.arb`. Never hardcode user-facing strings.
- Imports are absolute (`package:saldocerto/...`) and grouped by
  [tidy_imports](https://pub.dev/packages/tidy_imports).
- [CLAUDE.md](CLAUDE.md) lists the project conventions, including the rules that
  keep two accounts on the same device fully isolated.

CI (`.github/workflows/ci.yml`) runs tidy_imports, `flutter analyze`,
`flutter test` and a web build on every pull request.

## Releases

Versions are automatic. [Release Please](https://github.com/googleapis/release-please)
reads [Conventional Commits](https://www.conventionalcommits.org) on `main`
(`fix:` → patch, `feat:` → minor, `feat!:` → major), keeps a release PR with the
version bump and `CHANGELOG.md`, and creates the tag and GitHub Release when that
PR is merged. The release workflow then builds a signed APK and attaches it to the
release. It needs these repository secrets: `SUPABASE_URL`, `SUPABASE_ANON_KEY`,
`GOOGLE_WEB_CLIENT_ID`, `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`,
`ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD`.

For the Play Store:

```bash
flutter build appbundle --release    # build/app/outputs/bundle/release/app-release.aab
```

Release signing reads `android/key.properties` (template:
`android/key.properties.example`); without it the build falls back to the debug
key, which the Play Store rejects. Listing copy and the Data safety answers are in
[`dev-docs/`](dev-docs).

## Project structure

```
lib/
├── app/            # MaterialApp.router, theme, router
├── core/           # shared code: Supabase, offline sync, notifications, security, widgets
├── features/       # one folder per feature (auth, dashboard, budget, company, ...)
└── l10n/           # translations (ARB) and generated localizations
test/               # unit and widget tests, mirroring lib/
integration_test/   # end-to-end tests
supabase/
├── migrations/     # schema, RLS and RPCs, applied in order
└── functions/      # company-invite-email Edge Function
docs/               # GitHub Pages: privacy policy and account deletion
dev-docs/           # Play Store listing and Data safety notes
```

## Contributing

Issues and pull requests are welcome. Please open an issue first for anything
bigger than a small fix, write commits as Conventional Commits, and make sure
`flutter analyze`, `flutter test` and `dart run tidy_imports --exit-if-changed`
pass before you push.

## Security and privacy

Found a vulnerability? Please don't open a public issue. E-mail
**franklyn.dev.mobile@gmail.com** instead.

Data is stored in Supabase and isolated per user by Row Level Security. The app
has no ads, analytics or tracking. See the
[privacy policy](https://saldocerto.devfrs.com/privacy-policy.html).

## License

[MIT](LICENSE) © 2026 Franklyn R. Silva
