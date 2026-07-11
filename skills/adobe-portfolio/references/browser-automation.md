# Browser automation for Adobe Portfolio

Adobe Portfolio has no API/CLI/MCP. Everything runs through the editor UI in a
browser you control. The editor is a single-page app (SPA) that loads
asynchronously, so **always wait for it to settle before inspecting or acting**.

## Tooling: agent-browser first, Playwright fallback

1. **agent-browser CLI (preferred).** Fast, agent-native browser automation
   (`https://github.com/vercel-labs/agent-browser`). Use it to navigate, snapshot
   the accessibility tree, click by visible text/role, type, and screenshot. It
   reuses an existing browser profile, which is how the pre-authenticated
   `portfolio.adobe.com` session is picked up.
2. **Playwright (fallback).** If agent-browser is unavailable, use Playwright (the
   `playwright-cli` / `webapp-testing` skills, or Playwright MCP tools). Launch
   against the user's existing profile/session; do not spin up a fresh anonymous
   context that would be signed out.

Keep `SKILL.md` and this file tool-agnostic in spirit: describe the *action*
("click the Add Page control"), then use whichever tool is available.

## Session and auth

- The user must already be signed in. Never enter Adobe credentials, and never
  read, store, print, or transmit cookies or session tokens.
- Confirm reachability with `scripts/detect-session.sh` before starting. If the
  dashboard redirects to a sign-in screen, stop and ask the user to sign in in
  their browser, then resume.

## Reconnaissance-then-action (do this for every step)

1. Navigate to the target URL (`portfolio.adobe.com/sites` or the site editor).
2. **Wait for the SPA to settle** — wait for network idle and for a known editor
   landmark (page list, top toolbar, or "Add" control) to be present. Do not
   inspect the DOM before it settles.
3. Snapshot the accessibility tree and/or take a screenshot to map the UI.
4. Locate the target by **visible text or ARIA role first** (e.g. the button
   labeled "Preview", the menu item "Add Page"), falling back to stable
   attributes only when necessary. Avoid brittle auto-generated CSS classes and
   hashed IDs — the editor's markup changes between releases.
5. Perform the action, then re-snapshot/screenshot to verify it landed.

## Resilient targeting tips

- Prefer role + accessible name (button, menuitem, textbox) over CSS.
- The editor uses hover-reveal controls on modules and pages; you may need to
  hover an element before its edit/delete/drag handles appear.
- Reordering (pages and modules) is drag-and-drop. Use the tool's drag primitive
  on the drag handle; verify order by re-snapshotting rather than assuming.
- Uploads open a native file chooser — use the tool's file-upload primitive with
  an absolute local path. Wait for the upload/processing spinner to clear.
- Many panels open in side drawers or modals; wait for the drawer/modal to be
  present before targeting controls inside it.
- The editor autosaves drafts. Changes are not live until **Publish** — this is
  what makes Preview safe and Publish a consent-gated action.

## Verifying without publishing

- Use the editor's **Preview** to confirm rendered output. Preview does not
  change the live site.
- Re-open the affected page/module and confirm the new state via snapshot.
- Only publish when the user has explicitly approved (see `destructive-ops.md`).

## Common pitfalls

- Acting before the SPA settles → element-not-found or clicks on stale nodes.
- Targeting hashed CSS classes that change between releases → use text/role.
- Launching a fresh browser context that isn't signed in → all actions redirect
  to login. Always reuse the authenticated profile.
- Treating the text module as Markdown — it is rich text. Paste plain text and
  format via the module toolbar (see `pages-and-content.md`).
