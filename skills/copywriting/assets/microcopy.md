# Microcopy — <feature / screen / flow>

**Brief link:** <link to filled copy-brief.md>
**Scope:** <feature name / screen name / specific flow>
**Voice spec:** <link to brand voice doc>

> Microcopy is the words inside the product — buttons, labels, errors, empty states, tooltips, confirmations, placeholders. Users read every word.

---

## Buttons

### Primary action buttons

| Context | Button copy | Notes |
|---|---|---|
| Save form | <e.g. "Save changes"> | Verb-first. Specific. |
| Submit form | <e.g. "Send invite"> | Tell them what the submit does. |
| Create new | <e.g. "Create project"> | Name the thing being created. |
| Confirm | <e.g. "Send invite"> | Not "OK". |
| Delete | <e.g. "Delete forever"> | Honest about consequence. |

### Destructive action buttons

| Context | Button copy | Cancel button copy |
|---|---|---|
| Delete account | <"Delete account forever"> | <"Cancel"> |
| Delete data | <"Delete X items"> | <"Keep them"> |
| Cancel subscription | <"Cancel subscription"> | <"Keep subscription"> |
| Discard changes | <"Discard changes"> | <"Keep editing"> |

### Multi-step buttons

| Step | Button copy |
|---|---|
| Step 1 → 2 | <e.g. "Next: payment"> |
| Step 2 → 3 | <e.g. "Continue to billing"> |
| Back | <e.g. "Back to plan selection"> |
| Last step | <e.g. "Complete signup"> |

### Anti-patterns
- [ ] No "Submit" (default form text — change it)
- [ ] No "OK" (vague)
- [ ] No "Click here" (verbless, bad a11y)
- [ ] No ALL CAPS unless design system requires
- [ ] No Title Case (sentence case is faster to scan)

---

## Form labels & placeholders

| Field | Label | Placeholder example | Required? |
|---|---|---|---|
| Email | <"Email"> | <"name@company.com"> | Yes |
| Password | <"Password"> | (none — never preview) | Yes |
| Phone | <"Phone (mobile)"> | <"+1 (555) 123-4567"> | Optional |
| Company | <"Company"> | <"Acme Corp"> | Optional |
| Role | <"Job title"> | <"VP of Engineering"> | Optional |

### Form micro-rules
- [ ] Label above field, never inside as placeholder-only
- [ ] Placeholder shows an example, never instructions
- [ ] Required fields marked clearly (asterisk + word "Required")
- [ ] Optional fields explicitly labeled "(optional)"
- [ ] Validation errors specific and actionable

### Validation error examples

| Error | Bad | Good |
|---|---|---|
| Empty required | "Required" | "Email is required to send the invite." |
| Invalid format | "Invalid" | "Email needs an @. Try name@company.com." |
| Password too weak | "Password not strong enough" | "Password needs at least 12 characters and one number." |
| Field too long | "Too long" | "Project name must be under 64 characters." |
| Server-side check | "Invalid" | "We couldn't verify that. Try again or contact support." |

---

## Error messages

| Context | Error copy | Notes |
|---|---|---|
| 403 / no access | <"You don't have access to this project. Ask the owner to invite you, or switch accounts."> | Not "Error 403". |
| 404 / not found | <"We couldn't find that project. It may have been deleted, or you don't have access."> | Acknowledge both possibilities. |
| 500 / server error | <"Something went wrong on our end. Try again in a moment, or [contact support]."> | Take responsibility. |
| Connection lost | <"Lost connection. We'll retry when you're back online."> | Reassure, not blame. |
| Permission denied | <"You need [permission] to do that. Ask an admin for access."> | Specific + actionable. |
| File too large | <"PDFs must be under 10 MB. This one is 14 MB."> | Exact numbers. |
| Rate-limit hit | <"Too many requests. Try again in {time}."> | Specific wait time. |
| Validation failed | (See form section above) | Specific to the field. |

### Error tone rules
- [ ] Not the user's fault by default
- [ ] No exclamation marks
- [ ] No emoji
- [ ] No "Oops!" / "Whoopsie!" / "Uh oh!"
- [ ] Empathic, not apologetic ("Sorry but…" reads forced)
- [ ] Always include the next action

---

## Empty states

### Empty state template

For an empty `<feature/section>`:

| Element | Copy |
|---|---|
| H2 | <e.g. "No projects yet"> |
| Body | <e.g. "Projects organize your work and let you collaborate with your team."> |
| Primary CTA | <e.g. "Create your first project"> |
| Secondary | <e.g. "Read the projects guide"> — optional |
| Illustration brief | <description for design — show the feature in use, not a generic vector> |

### Empty states for this scope

#### <Screen / section name 1>
| Element | Copy |
|---|---|
| H2 | <…> |
| Body | <…> |
| CTA | <…> |

#### <Screen / section name 2>
(Repeat structure.)

#### <Screen / section name 3>
(Repeat structure.)

### Empty state rules
- [ ] Always include a CTA — never a dead end
- [ ] Explain what this section is for
- [ ] Show what success looks like (sample data, illustration)
- [ ] Avoid "Nothing to see here" / cricket emoji / "no results found 😢"

---

## Tooltips

| Trigger | Tooltip copy | Notes |
|---|---|---|
| <Hover icon X> | <e.g. "Locked rows can't be edited. Unlock from the row menu."> | One sentence. Useful info. |
| <Hover icon Y> | <e.g. "Workspace members can see this. Admins can edit it."> | Plain language. |

### Tooltip rules
- [ ] One sentence max
- [ ] On hover (desktop) and focus (keyboard a11y)
- [ ] Don't put critical info in tooltips (mobile users can't hover)
- [ ] Don't duplicate the icon's label
- [ ] Add real information, not decoration

---

## Confirmations / success messages

| Context | Toast / message |
|---|---|
| Saved | <"Saved."> |
| Item created | <"Project created. [View project]"> |
| Item deleted | <"Project deleted forever."> |
| Invite sent | <"Invite sent to {email}."> |
| Action completed | <"{Action} complete."> |

### Confirmation rules
- [ ] Concise — toast notifications auto-dismiss
- [ ] No exclamation marks for routine confirmations
- [ ] Surface next action when relevant
- [ ] Timing: 3–5 seconds for toasts, persistent for ongoing states

---

## Loading / progress states

| Context | Copy |
|---|---|
| Initial load | <"Loading your projects…"> (specific, not just "Loading…") |
| Long operation | <"Generating preview… about 30 seconds."> |
| Importing | <"Importing your contacts (350 of 1,200)…"> |
| Saving | <"Saving…"> (then) <"Saved."> |
| Processing | <"Processing… we'll email you when it's done."> (for very long jobs) |

### Loading rules
- [ ] Be specific — "Loading…" alone is forgettable
- [ ] Show progress when knowable
- [ ] Estimate honestly, don't say "Almost done!" every time

---

## Onboarding microcopy

| Element | Copy |
|---|---|
| Welcome screen | <e.g. "Welcome to {product}. Let's set up your first project."> |
| Step indicator | <e.g. "Step 2 of 5"> |
| Skip option | <e.g. "Skip for now"> — always visible |
| Completion | <e.g. "You're all set. {Action} now."> |

### Onboarding rules
- [ ] One step at a time
- [ ] Show progress
- [ ] Skip button always visible
- [ ] No coachmarks that repeat once dismissed

---

## Notifications

### Push notifications (4–10 words)

| Context | Copy |
|---|---|
| New message | <"Sarah sent you a message"> |
| Item ready | <"Your report is ready"> |
| Reminder | <"Meeting in 15 minutes"> |
| Action required | <"Approve {action} before {time}"> |

### In-app banners (one sentence + one action)

| Context | Copy |
|---|---|
| Trial ending | <"Your trial ends in 3 days. [Upgrade now]"> |
| Payment failed | <"We couldn't process your payment. [Update payment method]"> |
| Maintenance | <"We'll be down for maintenance Sunday 2–4am UTC."> |

---

## Modal copy

For destructive / irreversible actions:

| Element | Copy |
|---|---|
| Title | <"Delete this project?"> (the decision as a question) |
| Body | <"This will delete all 47 tasks and 12 files. This can't be undone."> (consequences specific) |
| Primary button | <"Delete forever"> (the destructive action) |
| Secondary button | <"Cancel"> or <"Keep project"> (the escape) |

For high-stakes destruction, add a confirm-by-typing step:

> Type `{project name}` to confirm.

---

## A11y check

- [ ] Link text understandable out of context (no "Click here" / "Learn more")
- [ ] Aria-labels on icon-only buttons
- [ ] Error messages associated with fields via `aria-describedby`
- [ ] Status changes announced via `aria-live`
- [ ] Color not the only indicator of error / success / warning
- [ ] Form labels always present, never placeholder-only

---

## Voice consistency check

- [ ] Same terminology across screens (don't switch "workspace" / "organization" / "team")
- [ ] Same person/pronouns (consistent "you" or impersonal)
- [ ] Contractions consistent (always "can't" or always "cannot")
- [ ] Tone shifts only with state, not with developer who wrote the string

---

## Self-audit

- [ ] No "Click here", "Submit", "Learn more", or other vague defaults
- [ ] All errors actionable
- [ ] All empty states have CTAs
- [ ] Destructive actions honest about consequences
- [ ] Voice consistent across this scope
- [ ] A11y rules met
- [ ] Humanizer pass complete
