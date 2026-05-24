# Supabase Auth

Supabase Auth is GoTrue-based. It issues short-lived JWTs (access tokens) and long-lived refresh tokens. JWT claims drive RLS in Postgres — keep that flow in mind when designing.

## Providers

- **Email/password**, **magic link**, **OTP** (email or phone).
- **OAuth**: Google, GitHub, Apple, Azure, Discord, Facebook, GitLab, Notion, Slack, Spotify, Twitch, Twitter, Zoom, etc.
- **SAML 2.0** for SSO (Pro plan+).
- **Phone** via Twilio, MessageBird, Vonage, etc.
- **Anonymous sign-ins** for trial flows; convert to a permanent identity later via `linkIdentity`.

## SDK choice (TypeScript)

- **Browser-only SPA** → `@supabase/supabase-js` directly with `createClient(url, anonKey)`.
- **Next.js / SvelteKit / Remix / any SSR** → `@supabase/ssr`. It handles cookie-based session storage so server components, route handlers, and middleware all see the same session. **Do not** use the older `@supabase/auth-helpers-*` packages for new projects — they're deprecated in favor of `@supabase/ssr`.
- **Mobile** → `supabase-flutter`, `supabase-swift`, `supabase-kt`.

## `@supabase/ssr` essentials (Next.js App Router)

Create three client factories: browser, server (RSC/Route Handlers), and middleware.

```ts
// utils/supabase/server.ts
import { createServerClient } from '@supabase/ssr'
import { cookies } from 'next/headers'

export async function createClient() {
  const cookieStore = await cookies()
  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
    {
      cookies: {
        getAll() { return cookieStore.getAll() },
        setAll(items) {
          try { items.forEach(({ name, value, options }) => cookieStore.set(name, value, options)) }
          catch { /* called from a Server Component — middleware will refresh */ }
        },
      },
    }
  )
}
```

In middleware, call `supabase.auth.getUser()` to refresh the session cookie on every request. **Never trust `getSession()` server-side** — it reads from the cookie without re-verifying with the Auth server. Always use `getUser()` for authentication decisions on the server.

## MFA

Supabase Auth supports TOTP (authenticator apps) and phone-based MFA. After login, check the user's [Authenticator Assurance Level](https://supabase.com/docs/guides/auth/auth-mfa):

```ts
const { data, error } = await supabase.auth.mfa.getAuthenticatorAssuranceLevel()
// data.currentLevel: 'aal1' | 'aal2'
// data.nextLevel:    'aal1' | 'aal2'
```

If `currentLevel < nextLevel`, send the user through `mfa.challenge` + `mfa.verify`. Enforce AAL2 on sensitive routes via RLS:

```sql
create policy "require aal2"
  on public.billing
  for all to authenticated
  using ((select auth.jwt() ->> 'aal') = 'aal2');
```

## Custom claims

For per-user data needed in RLS (org id, role, plan), use a [custom access token hook](https://supabase.com/docs/guides/auth/auth-hooks/custom-access-token-hook) — a Postgres function (or HTTP endpoint) Supabase calls when minting the JWT. The hook returns the claims to merge in.

```sql
create or replace function public.custom_access_token_hook(event jsonb)
returns jsonb language plpgsql stable as $$
declare claims jsonb; org_id uuid;
begin
  claims := event -> 'claims';
  select m.org_id into org_id
  from public.memberships m
  where m.user_id = (event ->> 'user_id')::uuid
  limit 1;
  if org_id is not null then
    claims := jsonb_set(claims, '{org_id}', to_jsonb(org_id::text));
  end if;
  return jsonb_set(event, '{claims}', claims);
end $$;
```

Then enable the hook in Auth settings (or `supabase/config.toml` for local dev). RLS can now read `(auth.jwt() ->> 'org_id')::uuid` with no JOIN.

## Session validation patterns

- Always `getUser()` on the server before authorization decisions.
- For Edge Functions invoked from a client, pass the `Authorization: Bearer <access_token>` header; create the client with `createClient(url, anonKey, { global: { headers: { Authorization: req.headers.get('Authorization') ?? '' } } })`. RLS then runs as the user.
- For Edge Functions that need to act as themselves (cron, webhooks), use the service role client and authorize manually.

## Rate limits & abuse

The dashboard exposes Auth rate limits: signups, OTP, magic links, token refresh. Tune them for production. Combine with hCaptcha / Turnstile on signup if you see abuse.

## Pitfalls

- Treating `getSession()` as authoritative on the server. It isn't — use `getUser()`.
- Storing extra user fields in `auth.users` (not allowed). Create a `public.profiles` table FK'd to `auth.users(id)` with a trigger on `auth.users` insert.
- Forgetting that email templates and redirect URLs must be configured per environment (dashboard → Auth → URL Configuration / Email Templates).
