// Supabase Edge Function: verify-purchase
//
// Server-side validation of a Google Play one-time purchase, so the premium
// entitlement (`profiles.plan`) is trustworthy instead of set by the (spoofable)
// client. The app calls this after a purchase/restore with the product id and
// purchase token; we verify it against the Google Play Developer API and, only
// if genuinely purchased, escalate the caller's plan with the service role.
//
// Setup (once):
//   1. Play Console → link a Google Cloud project → enable the "Google Play
//      Android Developer API".
//   2. Create a service account with access to your app, download its JSON key.
//   3. Store it as a secret:
//        supabase secrets set GOOGLE_SERVICE_ACCOUNT_JSON="$(cat sa.json)"
//   4. Deploy:  supabase functions deploy verify-purchase
//
// SUPABASE_URL / SUPABASE_ANON_KEY / SUPABASE_SERVICE_ROLE_KEY are injected by
// the platform.

import { createClient } from 'jsr:@supabase/supabase-js@2';
import { google } from 'npm:googleapis@140';

const PACKAGE_NAME = 'com.franklyn.saldocerto';

// Product id → plan, and a rank so we only ever escalate (pro implies no_ads).
const PLAN_FOR: Record<string, string> = {
  premium_remove_ads: 'no_ads',
  premium_pro: 'pro',
};
const RANK: Record<string, number> = { free: 0, no_ads: 1, pro: 2 };

function json(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { 'Content-Type': 'application/json' },
  });
}

Deno.serve(async (req) => {
  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL')!;
    const anonKey = Deno.env.get('SUPABASE_ANON_KEY')!;
    const serviceKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
    const saJson = Deno.env.get('GOOGLE_SERVICE_ACCOUNT_JSON');
    if (!saJson) return json({ error: 'not_configured' }, 500);

    // Identify the caller from their JWT.
    const authHeader = req.headers.get('Authorization') ?? '';
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const {
      data: { user },
    } = await userClient.auth.getUser();
    if (!user) return json({ error: 'unauthorized' }, 401);

    const { productId, purchaseToken } = await req.json();
    const plan = PLAN_FOR[productId];
    if (!plan || !purchaseToken) return json({ error: 'bad_request' }, 400);

    // Verify the purchase with Google Play.
    const auth = new google.auth.GoogleAuth({
      credentials: JSON.parse(saJson),
      scopes: ['https://www.googleapis.com/auth/androidpublisher'],
    });
    const publisher = google.androidpublisher({ version: 'v3', auth });
    const purchase = await publisher.purchases.products.get({
      packageName: PACKAGE_NAME,
      productId,
      token: purchaseToken,
    });
    // purchaseState: 0 = purchased, 1 = canceled, 2 = pending.
    if (purchase.data.purchaseState !== 0) {
      return json({ error: 'not_purchased' }, 402);
    }

    const admin = createClient(supabaseUrl, serviceKey);

    // Antifraude: um purchaseToken pertence a UMA conta. Se já foi resgatado por
    // outro usuário, recusa (evita compartilhar um token entre contas). O mesmo
    // usuário reapresentando o token (restaurar compra) é idempotente e segue.
    const { data: claim } = await admin
      .from('verified_purchases')
      .select('user_id')
      .eq('purchase_token', purchaseToken)
      .maybeSingle();
    if (claim && claim.user_id !== user.id) {
      return json({ error: 'token_already_claimed' }, 409);
    }
    if (!claim) {
      const { error: insErr } = await admin.from('verified_purchases').insert({
        purchase_token: purchaseToken,
        user_id: user.id,
        product_id: productId,
        order_id: purchase.data.orderId ?? null,
      });
      // Corrida: se dois requests inserirem o mesmo token ao mesmo tempo, a PK
      // rejeita o segundo. Revalida o dono; se for outra conta, recusa.
      if (insErr) {
        const { data: raced } = await admin
          .from('verified_purchases')
          .select('user_id')
          .eq('purchase_token', purchaseToken)
          .maybeSingle();
        if (raced && raced.user_id !== user.id) {
          return json({ error: 'token_already_claimed' }, 409);
        }
      }
    }

    // Grant with the service role, escalating only (never downgrade).
    const { data: current } = await admin
      .from('profiles')
      .select('plan')
      .eq('id', user.id)
      .single();
    const currentRank = RANK[current?.plan ?? 'free'] ?? 0;
    if (RANK[plan] > currentRank) {
      await admin.from('profiles').update({ plan }).eq('id', user.id);
    }

    return json({ plan });
  } catch (e) {
    // Loga o detalhe no servidor, mas devolve mensagem genérica ao cliente
    // (não vaza stack/interno para quem chama).
    console.error('verify-purchase error:', e);
    return json({ error: 'internal_error' }, 500);
  }
});
