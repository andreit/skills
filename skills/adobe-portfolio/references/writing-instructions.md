# Writing good Adobe Portfolio instructions

Your deliverable is a set of instructions a human follows in the Adobe Portfolio
editor — **not** browser automation. Adobe Portfolio has no API/CLI/MCP, and
automating its editor is flaky and expensive, so the human is the executor. Make
the steps so clear they can't get lost.

## Structure every instruction set the same way

1. **Anchor the start.** Begin from a known place: "Go to `portfolio.adobe.com/sites`
   and sign in if prompted," then "open **[site name]** to load the editor." Never
   start mid-flow.
2. **One action per numbered step.** Don't bundle "add a page and upload images and
   set the cover" into one step — split them.
3. **For each step, say three things:**
   - **Where** the control lives (left page list, top toolbar, the Design/Customize
     panel, a side drawer, a modal).
   - **What** it looks like or is labeled (e.g. the **+ Add Page** button, the gear/
     **Settings** icon).
   - **Expected result** — what the user should see after ("a new blank page appears
     in the list and opens in the canvas").
4. **End with a verification cue.** "Click **Preview** (top toolbar) to check it
   looks right." Preview never affects the live site.

## Handle UI variance honestly

- Control **labels and placement vary by theme and Portfolio release.** When unsure
  of the exact string, describe the control's purpose and location and tell the user
  what to look for: "Look for a **Publish** or **Update** button in the top-right of
  the editor toolbar."
- If a step depends on the theme (e.g. navigation on top vs. side), say so and give
  the user a way to identify their case.
- Invite correction: "If you don't see this, tell me what options you *do* see and
  I'll adjust."

## Manual actions to describe clearly

- **Hover-reveal controls:** many module and page controls (edit, delete, drag
  handle) appear only when the user hovers over the element. Tell them to hover.
- **Drag to reorder:** reordering pages (in the list) and modules (on the page) is
  drag-and-drop. Describe grabbing the drag handle and dropping in the new spot.
- **Uploads:** clicking an upload control opens the OS file picker; tell the user to
  select their file(s) and wait for the upload/processing spinner to finish.
- **Side-by-side layout:** describe dragging one module beside another to form
  columns.

## Key UI facts to weave into instructions

- **Draft vs. live:** the editor autosaves a **draft**; changes are **not visible to
  visitors until the site is published/updated.** This is why Preview is safe and
  publishing is a flagged, opt-in step.
- **Preview is non-destructive:** encourage the user to Preview often, including at
  multiple widths (desktop/tablet/mobile) for responsive checks.
- **Text module is rich text, not Markdown:** when you prepare copy (via the
  `markitdown` skill), give the user **plain text to paste**, then tell them to apply
  headings/bold/links/lists using the module's formatting toolbar. Markdown syntax
  will not render.
- **Images:** upload into Image or Photo Grid modules; remind the user to set **alt
  text** for accessibility/SEO.

## Flag destructive steps (don't bury them)

For any step in `references/destructive-ops.md` (publish, unpublish, delete site/
page/collection, switch theme, change/disconnect a live domain, add/change a
site-wide password, paid actions), put a visible warning **immediately before** the
step, state whether it's reversible, and ask the user to confirm they want to
proceed. You are not clicking it — but you must make the point of no return obvious.

## Offer verification at milestones (not every step)

After a meaningful unit of work — a page fully built, a theme switched, settings
changed, or right before/after publishing — ask the user to Preview and report what
they see, or to share a screenshot. Then troubleshoot from their report. Avoid
asking for confirmation after every trivial change; that's noise. Verify at
milestones.
