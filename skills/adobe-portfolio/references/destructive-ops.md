# Destructive & consent-required operations

Never perform any operation below without first stating the exact intent and
getting **explicit user consent**. When possible, verify via Preview instead of
publishing. Default posture is read/reconnaissance; escalate to these only on
clear approval.

## Requires explicit consent — always

| Operation | Why | Undo? |
|---|---|---|
| **Publish / Update site** | Pushes the current draft live to visitors | Re-publishable; can unpublish, but the change was public |
| **Unpublish site** | Takes the live site offline | Re-publishable; draft retained |
| **Delete a site** | Permanently removes the site | **No — irreversible** |
| **Delete a page or collection** | Removes content | **No — not recoverable in-editor** |
| **Switch theme** | Restyles the entire site; may reset customizations | Can switch back, but manual tweaks may be lost |
| **Connect / disconnect / change a live domain** | Can take the site offline during DNS propagation | Reconnectable; downtime while propagating |
| **Change the built-in domain / default site** | Changes the site's public URL / which site is served | Reversible, but breaks existing links |
| **Add / change / remove a site-wide password** | Changes who can view the live site | Reversible |
| **Buying a domain (Namecheap) or any paid action** | Spends money | Subject to registrar/refund policy |
| **Disable an integration that deletes synced pages** | May remove imported content | May require re-import |

## Safe without special consent

- Opening the dashboard/editor and inspecting state.
- Adding/editing pages and modules in the **draft** (not yet live).
- Reordering pages/modules in the draft.
- Editing settings/SEO/design in the draft (they only affect visitors after a
  publish, which is itself consent-gated).
- **Preview** at any width.

## Confirmation pattern

Before a consent-required action, say plainly:
- what the action is,
- what it affects (which site/page/domain),
- whether it's reversible,
- and ask for a clear yes.

Then, and only then, execute — and verify + report the result afterward.

## Credentials & privacy

- Never enter, request, store, print, or transmit Adobe credentials, cookies, or
  session tokens. Rely on the user's existing signed-in browser session.
- `scripts/detect-session.sh` reports session *status* only — never secrets.
