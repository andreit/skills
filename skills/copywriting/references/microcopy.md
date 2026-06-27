# Microcopy / UX writing

Microcopy is the words that live inside the product: buttons, labels, errors, empty states, tooltips, confirmations, placeholders. It's the highest-leverage copy in the product because users read every word.

## Principles

1. **Clarity over cleverness.** A button labeled "Save" beats "Capture this moment." Every time.
2. **Verb-first for actions.** "Save changes" / "Delete account" / "Send invite."
3. **Be honest about what happens.** "Delete forever" is honest. "Remove" is ambiguous. "Archive" implies recoverability.
4. **Use the user's language.** If the audience says "deck," don't use "presentation."
5. **One voice across the product.** Tone shifts per state (calm by default, empathic in errors, celebratory in wins) but voice is constant.

## Buttons

| Pattern | Good | Bad |
|---|---|---|
| **Primary action** | "Save changes" | "Submit" |
| **Destructive** | "Delete forever" | "Remove" / "Yes" |
| **Confirm** | "Send invite" | "OK" |
| **Cancel** | "Cancel" / "Keep editing" | (don't omit) |
| **Multi-step "next"** | "Next: payment" / "Continue to billing" | "Next" |
| **Multi-step "back"** | "Back to plan selection" | "Back" |
| **Modal close** | "×" plus aria-label "Close" | (no aria) |

**Rules:**
- Sentence case. Not Title Case. Not ALL CAPS (unless the button style demands it visually).
- Verb first.
- Match the destination: "View invoice" sends to /invoice, not /billing.
- Pair destructive buttons with descriptive cancel: "Delete forever" + "Keep account."

## Form labels & placeholders

- **Labels always present.** Not just placeholder text — that disappears when typing and fails a11y.
- **Labels above the field**, not beside or inside. Easier to scan, works on mobile.
- **Placeholder shows an example**, not instructions. `name@company.com` not "Enter your email."
- **Required fields**: mark with asterisk *and* word "Required" for a11y.
- **Optional fields**: explicitly mark "(optional)" — fewer surprises.

Field name patterns:

| Bad | Good |
|---|---|
| "User name" | "Name" or "Full name" |
| "E-mail address" | "Email" |
| "Telephone" | "Phone" |
| "Mobile" | "Phone (mobile)" |
| "Pwd" | "Password" |
| "Re-enter password" | "Confirm password" |

## Error messages

The hardest microcopy. Three jobs at once: explain what went wrong, what to do about it, and not make the user feel stupid.

**Structure:**
1. **What happened** — in plain language.
2. **Why** — if non-obvious.
3. **What to do** — specific next action.

| Bad | Good |
|---|---|
| "Error 403" | "You don't have access to this project. Ask the owner to invite you, or switch accounts." |
| "Invalid input" | "Email needs an @. Try `you@example.com`." |
| "Something went wrong." | "We couldn't save your changes. Check your connection and try again." |
| "Required field" (alone) | "Email is required to send invites." |
| "Server error" | "We're having trouble on our end. Try again in a moment, or [contact support]." |
| "Password not strong enough" | "Password needs at least 12 characters with one number." |

**Tone:**
- **Not the user's fault by default.** "We couldn't load your projects" not "You did something wrong."
- **Empathic, not apologetic.** Don't grovel: "We're sooooo sorry!" — feels manipulative.
- **Specific, not vague.** "File too large" → "PDFs must be under 10 MB. This one is 14 MB."
- **No exclamation marks in errors.** Adds anxiety.
- **No emoji in errors.** Trivializes.

## Empty states

The empty-state is the highest-converting moment in the product. The user has just arrived and has zero context. Use it.

**Three jobs:**
1. **Explain what this screen is for.**
2. **Show what success looks like** (sample data, illustration).
3. **Give them the next action.**

Example for an empty "Projects" tab:
- **H2**: "No projects yet"
- **Body**: "Projects organize your work and let you collaborate with your team."
- **CTA**: "Create your first project"

**Anti-patterns:**
- Empty state with no CTA. (Dead-end.)
- Witty empty state with no instructions. ("Nothing to see here! 🦗" — useless.)
- Empty state that just says "Empty." (Hostile.)

## Confirmations & success messages

- **Action confirmed concisely.** "Invite sent." "Saved." "Deleted forever."
- **No exclamation marks** for most confirmations. Reads forced.
- **Surface next action** when relevant. "Saved. [View changes] or [Keep editing]."
- **Timing**: toasts auto-dismiss after 3–5s; persistent banners only for ongoing states.

## Loading & progress states

- **Skeleton screens > spinners** for content loads. Reduces perceived wait.
- **Specific loading text** beats "Loading…": "Importing your contacts…" / "Generating preview…"
- **Progress bars** for anything over 5s with knowable duration.
- **Estimate honestly** if you estimate at all. "About 30 seconds" is fine; "Almost done!" used too often kills trust.

## Tooltips

- **One sentence.** If you need two, it's a docs link, not a tooltip.
- **Triggered on hover/focus**, not on tap (mobile users can't hover).
- **Useful information**, not labels duplicating the icon.
- **Plain language**, no jargon.

Good: "Locked rows can't be edited. Unlock from the row menu."
Bad: "Locked." (just restates the icon)

## Onboarding microcopy

- **One step at a time.** No "Step 1 of 27."
- **Show progress** if it's multi-step: "Step 2 of 5."
- **Skip button visible.** Forcing onboarding = exit.
- **Empty states do the work** — guide on first use, not in a separate flow.
- **Tooltips/coachmarks sparingly** — dismissible, never repeating once dismissed.

## Notifications & in-app messages

- **Push notification copy: 4–10 words.** Specific. Actionable.
  - Good: "Sarah sent you a Loom"
  - Bad: "You have a new notification"
- **In-app banner copy: one sentence + one action.**
- **Email subject + body: see `email.md`.**

## Modal copy

- **Modal title = the question / decision** ("Delete this project?")
- **Body = consequences** ("This will delete all 47 tasks and 12 files. This can't be undone.")
- **Primary button = the action** ("Delete forever")
- **Secondary button = the escape** ("Cancel" or "Keep project")

For destructive actions, **make the user pause**. Confirm-by-typing for irreversible high-stakes (delete account, delete production data).

## A11y rules for microcopy

- **Link text must stand alone.** Screen readers list all links on a page. "Click here" / "Learn more" are useless.
- **Aria-labels on icon-only buttons.** A pencil icon needs `aria-label="Edit"`.
- **Error messages associated with fields** via `aria-describedby`.
- **Status changes announced** via `aria-live` regions.
- **Don't rely on color alone** to convey error/success/warning. Add an icon + word.
- **Form labels always present**, never placeholder-only.

## Voice consistency

Within a product, microcopy voice should be consistent. Build a small voice spec (see `voice-and-tone.md`):

- Person: do we say "you," "your," or stay impersonal?
- Contractions: "can't" or "cannot"?
- Tone defaults: warm? neutral? clinical?
- Specific words we use: "team" vs "organization," "project" vs "workspace," "invite" vs "add."

Document the choices. New writers should be able to read the spec and write consistent microcopy.

## Anti-patterns

- **Punny error messages.** "Whoopsie!" "Oh fudge!" Trivializes.
- **Brand voice in destructive modals.** Don't be quirky when deleting data.
- **Vague success states.** "All set!" — set for what?
- **Unactionable error messages.** "Something went wrong" — what do I do?
- **Hidden actions.** Buttons that depend on hover-only interactions on mobile.
- **Microcopy that requires the visual to make sense.** Screen readers don't see the visual.
- **Inconsistent terminology.** "Workspace" on one screen, "organization" on the next, "team" on the third.
