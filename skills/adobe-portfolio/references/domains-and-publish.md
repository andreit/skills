# Domains & publish lifecycle

Docs:
- Domains: `https://help.myportfolio.com/hc/en-us/categories/360002765773-Domain-Names`
- Editor lifecycle: `https://help.myportfolio.com/hc/en-us/sections/360005661774-The-Editor`

## Domains

### Built-in domain
- Every site gets a free built-in `*.myportfolio.com` subdomain. It can be changed
  in settings; changing it changes the site's public URL.

### Custom domains
- **Connect a custom domain** you already own by mapping DNS to Adobe Portfolio.
- **Domain Connect** offers a simplified, guided setup with supported registrars.
- **Manual DNS** configuration is available for other registrars (set the records
  Adobe specifies at your DNS provider).
- **Buying a domain** is possible from within Portfolio (powered by Namecheap),
  including auto-renewal controls.
- **SSL** certificates are provisioned automatically for connected domains.
- **Disconnect / reconnect** flows exist for troubleshooting.

**Confirm before changing a live domain.** Disconnecting or repointing a domain
that's already serving the live site can take the site offline for visitors during
propagation — treat as destructive (`destructive-ops.md`). The agent can guide DNS
steps but the user performs registrar-side changes and any purchases.

## Preview (safe)

- Use **Preview** to see the site as visitors would, without affecting the live
  site. This is the primary verification tool — use it freely.
- Preview at desktop/tablet/mobile widths for responsive checks.

## Publish / update (consent-gated)

- Editor changes stay as a **draft** until published. **Publishing** makes the
  current draft live; on an already-published site the control is **Update**.
- **Never publish or update without explicit user consent.** State exactly what
  will go live, then wait for approval. After publishing, report the live URL and
  re-check it loads.

## Unpublish (consent-gated)

- **Unpublishing** takes the site offline (visitors can no longer reach it). The
  content/draft is retained and can be re-published. Confirm before unpublishing.

## Delete site (destructive, irreversible)

- Deleting a site is permanent. Never do this without explicit, unambiguous user
  confirmation — see `destructive-ops.md`.
