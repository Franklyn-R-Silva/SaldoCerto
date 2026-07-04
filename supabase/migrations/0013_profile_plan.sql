-- SaldoCerto — migration 0013
-- Run in the Supabase SQL Editor after 0012.
--
-- Mirrors the user's purchased plan into their profile, so the entitlement is
-- known server-side (for future server-gated features, analytics, or a web/iOS
-- client). Google Play Billing remains the source of truth for *granting* — the
-- app writes this column when a purchase is detected/restored.
--   free   — no purchase (default)
--   no_ads — bought "remove ads"
--   pro    — bought Pro (no ads + future features)

alter table public.profiles
  add column if not exists plan text not null default 'free'
  check (plan in ('free', 'no_ads', 'pro'));
