# Data safety — Play Console answers

Answers for the Play Console **Data safety** form, derived from the real
permissions (`android/app/src/main/AndroidManifest.xml`) and dependencies
(`pubspec.yaml`). Check each line before submitting: it is a compliance
statement, and it must match `docs/privacy-policy.html`.

Permissions: `INTERNET`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`,
`USE_BIOMETRIC`. `AD_ID` is explicitly removed (`tools:node="remove"`).
Data-related dependencies: `supabase_flutter`, `firebase_crashlytics`,
`google_sign_in`, `local_auth`. No ads, analytics or billing SDKs.

## General questions

- **Does the app collect or share user data?** → **Yes** (collects; see below).
- **Is data encrypted in transit?** → **Yes** (HTTPS to Supabase and Firebase).
- **Can users request data deletion?** → **Yes**: in-app account deletion
  (Settings → Account → Delete my account) plus
  https://saldocerto.devfrs.com/account-deletion.html.
- **Does the app use the advertising ID?** → **No**.
- **Does the app contain ads?** → **No**.

## Data types collected

| Data type | Source | Collected | Shared | Purpose | Required |
|---|---|---|---|---|---|
| **Email address** (Personal info) | Supabase Auth | Yes | No¹ | Account management | Yes |
| **Name** (Personal info) | Profile (optional) | Yes, if filled | No¹ | App functionality | No |
| **Other financial info** (salary, transactions, budgets, goals, wallets) | Supabase | Yes | No¹ | App functionality | Yes |
| **Email address of invitees** (company mode) | Invite flow | Yes, if used | No¹ ² | App functionality | No |
| **Photos** (company logo picked by the user) | Company settings → Supabase Storage | Yes, if used | No¹ | App functionality | No |
| **Crash logs / Diagnostics** | `firebase_crashlytics` | Yes | No¹ | App functionality (stability) | No |

¹ Supabase, Firebase and Resend act as **service providers** (processors) for the
app; the data isn't sold or passed to third parties for their own use. Under
Google's definitions, using a service provider is not "sharing".
² The invitee's e-mail and the company name go to Resend only to deliver the
invite e-mail (`supabase/functions/company-invite-email`).

## Not collected (don't declare)

- **Biometrics** (`local_auth` / `USE_BIOMETRIC`): verification happens on the
  device (Android KeyStore); the app never receives biometric data.
- **Location, contacts, other files, SMS, app activity/analytics, device or
  advertising IDs, purchase history**: not used.
- `POST_NOTIFICATIONS` / `RECEIVE_BOOT_COMPLETED`: local bill reminders; they
  don't collect data.
