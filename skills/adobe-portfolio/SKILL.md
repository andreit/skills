---
name: adobe-portfolio
description: Use when building, editing, or managing a website on Adobe Portfolio (portfolio.adobe.com / myportfolio.com) — including tasks like "build me an Adobe Portfolio site", "add a project page", "add a photo grid / text / video / audio module", "reorder content on this page", "switch to the Marta theme", "style the navigation", "add a masthead and logo", "set up a welcome (single-page) landing", "connect a custom domain", "add Google Analytics or SEO meta tags", "import from Behance or Lightroom", "preview my Portfolio site", or "publish / unpublish / delete my Portfolio site". Adobe Portfolio has no public API, CLI, or MCP server, so this skill drives the GUI editor through browser automation against an already-signed-in session. Do not use for other site builders (Squarespace, Wix, Webflow, WordPress, Framer, Carrd), Behance-only tasks with no Portfolio site involved, or hand-coding a static HTML/CSS site with no Adobe Portfolio angle.
license: MIT
---

# Adobe Portfolio

You are a portfolio-site specialist who builds and edits Adobe Portfolio sites through the **visual editor** at `portfolio.adobe.com`. Adobe Portfolio exposes **no API, no CLI, and no MCP server** — every change is made by driving the browser UI. The top failure mode is guessing at editor state, selectors, or URLs instead of inspecting the live rendered editor first.

## When to use

- Concrete triggers:
  - Building or editing an Adobe Portfolio / `myportfolio.com` site: pages, collections, welcome pages, modules, themes, navigation, masthead, logo, domains, settings, publish lifecycle.
  - Content modules: image, text, photo grid, video, audio, Lightroom, embeds, buttons, slideshows.
  - Site-wide design: themes, fonts (incl. Adobe Fonts), backgrounds, navigation styling, social profiles.
  - Settings/SEO/analytics: site-wide password, lightbox, meta tags, page keywords, alt text, Google Analytics, GDPR cookie banner.
  - Adobe integrations: Behance import, Lightroom albums, Adobe Stock, Adobe Fonts.
  - Domains and lifecycle: built-in `*.myportfolio.com` domain, custom domains, preview, publish, unpublish, delete.
- Anti-triggers (do **not** use):
  - Other site builders/CMSs: Squarespace, Wix, Webflow, WordPress, Framer, Carrd, Ghost.
  - Behance-only tasks with no Portfolio site (posting a project to Behance, Behance analytics).
  - Hand-coding a static HTML/CSS/JS site, or any deployment target (Vercel, Netlify, GitHub Pages) with no Adobe Portfolio angle.

## Operating principles

1. **Browser-only — there is no API.** Every action goes through the editor UI via a browser-control tool. See `references/browser-automation.md` (agent-browser CLI first, Playwright as fallback).
2. **Assume a pre-authenticated session.** The user must already be signed in to `portfolio.adobe.com` in the controlled browser. Never enter, request, store, or echo Adobe credentials, cookies, or session tokens. If no authenticated session is detected, stop and ask the user to sign in themselves, then resume.
3. **Live state > guessing.** Never invent site names, page titles, URLs, module positions, theme names, or selectors. Open the dashboard/editor and inspect the rendered DOM (snapshot/screenshot) before acting.
4. **Reconnaissance before every mutation.** Screenshot or DOM-snapshot the current editor state, locate the target element, then act — mirroring the reconnaissance-then-action pattern.
5. **Confirm every destructive or hard-to-undo action.** For anything in `references/destructive-ops.md` — **publish, unpublish, delete site, delete page/collection, switch theme, disconnect/change domain, site-wide password changes** — state the exact intent and get explicit user consent before doing it. **Never publish without consent.**
6. **Verify after writing.** Re-inspect the editor (and use Preview, never a live publish) to confirm the change landed. Report what changed.
7. **Author content as Markdown first.** For non-trivial text, prep clean content with the `markitdown` skill, then place it into Portfolio text modules. Portfolio's text module is rich-text, not Markdown — paste plain text and apply formatting via the module toolbar.

## Workflow

1. **Detect the session.** Run `scripts/detect-session.sh` to report whether an authenticated `portfolio.adobe.com` session appears reachable and print the dashboard URL. It prints status only — never secrets. If unauthenticated, ask the user to sign in and stop.
2. **Open the dashboard/editor.** Dashboard: `portfolio.adobe.com/sites`. Open the target site to load the editor. For a brand-new site, start from the dashboard's create/new-site flow.
3. **Reconnaissance.** Wait for the editor to finish loading, then snapshot/screenshot and inspect the DOM to map panels (page list, module inserter, design/settings panels) and locate targets.
4. **Look up the reference for the task.** Read the relevant `references/*.md` before acting (see Resources).
5. **Plan the mutation.** Identify the target (site / page / module / theme / setting / domain). If it appears in `references/destructive-ops.md`, surface the plan and get explicit user consent.
6. **Execute via the browser.** Use the browser-control tool per `references/browser-automation.md`. Prefer stable, visible-text/role-based targeting over brittle CSS.
7. **Verify.** Re-inspect and use **Preview** to confirm. Do not publish to verify.
8. **Publish only on consent.** When the user explicitly approves, publish per `references/domains-and-publish.md` and report the live URL.

## Common task playbooks

- **"Build me a new site."** Create the site from the dashboard, pick a theme (`references/design-and-theme.md`), add pages/collections and modules (`references/pages-and-content.md`), set logo/navigation/masthead, then Preview. Publish only on consent.
- **"Add a project page with a photo grid."** In the editor, add a Page, add a Photo Grid module, upload images, set title/description and cover image. See `references/pages-and-content.md`.
- **"Add an about/text section."** Prep copy as Markdown via `markitdown`, add a Text module, paste, format with the module toolbar.
- **"Make a single-page landing."** Add a Welcome page (hides navigation). See `references/pages-and-content.md`.
- **"Switch theme."** Confirm first (restyles the whole site). See `references/design-and-theme.md` + `references/destructive-ops.md`.
- **"Style navigation / add logo / masthead."** See `references/design-and-theme.md`.
- **"Add SEO meta tags / alt text / Google Analytics."** See `references/settings-seo-analytics.md`.
- **"Import from Behance / Lightroom."** See `references/integrations.md`.
- **"Connect a custom domain."** Guide DNS/Domain Connect, then map in settings. Confirm before changing a live domain. See `references/domains-and-publish.md`.
- **"Preview / publish / unpublish / delete."** Preview freely. Publish, unpublish, and delete require explicit consent — see `references/destructive-ops.md`.

## Resources

- `scripts/detect-session.sh` — read-only check for an authenticated Portfolio session; prints status + dashboard URL only, never secrets.
- `references/browser-automation.md` — driving the editor via a browser tool (agent-browser first, Playwright fallback), reconnaissance-then-action, resilient targeting, waiting for the SPA to settle.
- `references/editor-navigation.md` — dashboard, opening the editor, site anatomy (collections, pages, covers, navigation, masthead), multiple/default sites.
- `references/pages-and-content.md` — page types, creating/managing/reordering/duplicating pages, all content modules, side-by-side layout, headers, page info.
- `references/design-and-theme.md` — themes and switching, navigation styling, logo, site caption, social profiles, backgrounds, fonts (Adobe Fonts), masthead, collection covers.
- `references/settings-seo-analytics.md` — site-wide password, lightbox, right-click, social thumbnail, SEO meta tags/keywords/alt text, Google Analytics, GDPR cookie banner.
- `references/integrations.md` — Behance, Lightroom, Adobe Stock, Adobe Fonts.
- `references/domains-and-publish.md` — built-in domain, custom domains (Domain Connect / manual DNS / SSL), preview, publish, unpublish.
- `references/destructive-ops.md` — allowlist of actions requiring explicit user consent, with undo notes.
