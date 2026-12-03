# Security policy

## Supported versions

Only the latest release (and `main`) gets security fixes.

## Reporting a vulnerability

Please **don't open a public issue** for security problems. Report them
privately instead:

- through GitHub's [private vulnerability reporting](https://github.com/Franklyn-R-Silva/SaldoCerto/security/advisories/new), or
- by e-mail to **franklyn.dev.mobile@gmail.com**.

Include what you found, how to reproduce it and the impact you expect. You'll
get an answer within a few days, and a fix or a plan as soon as the problem is
confirmed. Credit is given in the release notes unless you prefer otherwise.

## Scope

- The Flutter app in this repository and its Supabase schema
  (`supabase/migrations/`), including Row Level Security policies and RPCs.
- The Edge Function in `supabase/functions/`.

The app only ever ships the Supabase **publishable/anon** key; data access is
enforced by Row Level Security on the server. A bypass of those policies, or
any way to read or change another account's data, is in scope.
