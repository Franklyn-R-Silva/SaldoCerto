// Supabase Edge Function: company-invite-email
//
// Sends a company invite to an e-mail address. The invite CODE is generated
// server-side via the existing `create_company_invite` RPC (which self-checks
// that the caller is an owner/admin of the company), then e-mailed via Resend.
// The service_role key is never exposed to the app — it stays here.
//
// Setup (once):
//   1. Create a Resend account, verify a sending domain, get an API key.
//   2. Store secrets:
//        supabase secrets set RESEND_API_KEY="re_xxx"
//        supabase secrets set INVITE_FROM_EMAIL="convites@seu-dominio.com"
//   3. Deploy:  supabase functions deploy company-invite-email
//
// SUPABASE_URL / SUPABASE_ANON_KEY are injected by the platform.
//
// Response: { code, emailSent }. If e-mail isn't configured or fails, the
// invite still exists and `code` is returned so the app can show it as a
// fallback (share the code manually).

import { createClient } from 'jsr:@supabase/supabase-js@2';

// The company name is typed by whoever created the company, so it is untrusted
// HTML: escape it, or anyone could send a fake "confirm your account" link
// from our verified sending domain.
function escapeHtml(s: string): string {
  return s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
}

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

    // Identify the caller from their JWT and act AS them (so the RPC's
    // owner/admin check and RLS apply — no privilege escalation here).
    const authHeader = req.headers.get('Authorization') ?? '';
    const userClient = createClient(supabaseUrl, anonKey, {
      global: { headers: { Authorization: authHeader } },
    });
    const {
      data: { user },
    } = await userClient.auth.getUser();
    if (!user) return json({ error: 'unauthorized' }, 401);

    const { companyId, email, role } = await req.json();
    const cleanEmail = typeof email === 'string' ? email.trim() : '';
    if (!companyId || !cleanEmail || !cleanEmail.includes('@')) {
      return json({ error: 'bad_request' }, 400);
    }
    const inviteRole = role === 'admin' ? 'admin' : 'member';

    // Generate the invite code (RPC verifies caller is owner/admin, else raises
    // 42501 → surfaced as an error here → 403).
    const { data: code, error: rpcErr } = await userClient.rpc(
      'create_company_invite',
      { cid: companyId, invite_role: inviteRole },
    );
    if (rpcErr || !code) {
      return json({ error: 'not_authorized' }, 403);
    }

    // Fetch the company name for a friendlier e-mail (best effort).
    const { data: company } = await userClient
      .from('companies')
      .select('name')
      .eq('id', companyId)
      .maybeSingle();
    const companyName = String(company?.name ?? 'uma empresa').slice(0, 80);

    // Send the e-mail via Resend, if configured.
    const resendKey = Deno.env.get('RESEND_API_KEY');
    const fromEmail = Deno.env.get('INVITE_FROM_EMAIL');
    let emailSent = false;
    if (resendKey && fromEmail) {
      const html = `
        <p>Você foi convidado para <strong>${escapeHtml(companyName)}</strong> no SaldoCerto.</p>
        <p>Abra o app, entre em <em>Empresa → Entrar com código</em> e use:</p>
        <p style="font-size:22px;font-weight:700;letter-spacing:2px">${code}</p>
        <p>O código expira em 7 dias.</p>`;
      const res = await fetch('https://api.resend.com/emails', {
        method: 'POST',
        headers: {
          'Authorization': `Bearer ${resendKey}`,
          'Content-Type': 'application/json',
        },
        body: JSON.stringify({
          from: fromEmail,
          to: cleanEmail,
          subject: `Convite para ${companyName} no SaldoCerto`,
          html,
        }),
      });
      emailSent = res.ok;
      if (!res.ok) {
        console.error('resend error:', res.status, await res.text());
      }
    }

    return json({ code, emailSent });
  } catch (e) {
    console.error('company-invite-email error:', e);
    return json({ error: 'internal_error' }, 500);
  }
});
