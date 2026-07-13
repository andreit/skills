# Destructive & confirmation-required steps to flag

You don't click anything in Adobe Portfolio — the user does. Your job is to make
sure the user never trips a destructive or irreversible step unaware. For any step
below, put a visible warning **immediately before** it in your instructions, state
whether it can be undone, and ask the user to confirm they want to proceed before
they do it. Prefer steering the user to **Preview** to check their work instead of
publishing to check.

## Flag these — always warn and get a go-ahead first

| Step | Why it's risky | Undo? |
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

## Safe — no special warning needed

- Opening the dashboard/editor and looking around.
- Adding/editing pages and modules in the **draft** (not yet live).
- Reordering pages/modules in the draft.
- Editing settings/SEO/design in the draft (these only reach visitors after a
  publish, which is itself a flagged step).
- **Preview** at any width.

## How to warn in your instructions

Right before a risky step, state plainly:
- what the step does,
- what it affects (which site / page / domain),
- whether it's reversible,
- and ask the user to confirm before doing it.

Example: "⚠️ **Next step publishes your site — it becomes visible to everyone.**
If you're ready, click **Publish** in the top-right. Tell me once it's live and I'll
help you verify it."

## Credentials & privacy

- Never ask the user to share Adobe credentials, cookies, or session tokens, and
  never request them yourself. The user signs in on their own in their browser.
