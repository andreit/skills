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

**Flag changes to a live domain before the user makes them.** Disconnecting or
repointing a domain that's already serving the live site can take the site offline
for visitors during propagation — treat as destructive (`destructive-ops.md`). Guide
the DNS steps, but the user performs registrar-side changes and any purchases.

## Preview (safe)

- Use **Preview** to see the site as visitors would, without affecting the live
  site. This is the primary verification tool — use it freely.
- Preview at desktop/tablet/mobile widths for responsive checks.

## Publish / update (flag before the user does it)

- Editor changes stay as a **draft** until published. **Publishing** makes the
  current draft live; on an already-published site the control is **Update**.
- **Always flag publishing/updating and get the user's go-ahead first.** In your
  instructions, state exactly what will go live before the publish step. After they
  publish, ask for the live URL and help verify it loads.

## Unpublish (flag before the user does it)

- **Unpublishing** takes the site offline (visitors can no longer reach it). The
  content/draft is retained and can be re-published. Warn the user before this step.

## Delete site (destructive, irreversible)

- Deleting a site is permanent. Warn the user unambiguously and confirm they intend
  it before they proceed — see `destructive-ops.md`.
