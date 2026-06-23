# User stories

A user story is a **short, simple description of a feature told from the perspective of the person who desires it** (Mike Cohn). It exists to start a conversation, not to capture every detail.

## The canonical template

> **As a** *<persona>*, **I want** *<goal>*, **so that** *<benefit>*.

Three required slots. If any slot is missing, the story is broken.

- **Persona** — who specifically. Not "a user". Not "the system".
- **Goal** — what they want to *accomplish*, not what they want the UI to do.
- **Benefit** — why they want it. The outcome. The *so-that* is the most important part.

## Cohn's 3 C's (Ron Jeffries, 2001)

Every story has three layers:

1. **Card** — the written one-liner. A placeholder, not a spec. Historically literally an index card.
2. **Conversation** — the real requirement lives in discussion between PO, devs, designers, and stakeholders. The card *points to* the conversation; it does not replace it.
3. **Confirmation** — the acceptance criteria. How we will know the story is done.

**Implication:** never treat a story card as a contract. If devs need more context, the answer is more conversation, not more text on the card.

## INVEST (Bill Wake, 2003)

Every story must pass all six. If it fails any letter, rewrite or split.

| Letter | Check | Failure mode |
|---|---|---|
| **I**ndependent | Can it ship without other stories? | Stories coupled in sequence — collapse or re-slice. |
| **N**egotiable | Is room left for design / impl discussion? | Story over-specifies the solution — strip implementation. |
| **V**aluable | Does it deliver visible user / business value? | "Technical task" with no user-visible change — see splitting.md (Path / Spike). |
| **E**stimable | Do the devs have enough context to size it? | Too vague, or depends on unknown research — add a spike. |
| **S**mall | Does it fit in one sprint comfortably? | Epic in disguise — split via SPIDR. |
| **T**estable | Can we write AC that pass / fail unambiguously? | "Make it intuitive" — replace with measurable AC. |

## Persona shape (lightweight)

Don't write a 5-page marketing persona. For a story, you need:

```
Name: Diana the District Manager
Role / context: Manages 8 retail stores across one region.
Primary job: Allocate weekly staff hours across stores.
Pain point: Doesn't see store-by-store sales trends until Monday's email.
Tech comfort: Reads spreadsheets fluently. Won't install a desktop app.
```

If the team already has a persona library, reference it by name (`Diana`) instead of repeating it.

## Bad → good rewrites

### Solution-mandating

❌ **Bad:** *As a user, I want a React modal with a date picker so I can pick a date.*

Problems: not Negotiable (mandates React + modal), no user benefit, persona is "a user", goal *is* the UI.

✅ **Good:** *As a district manager, I want to filter the staffing report by a date range, so I can compare last week to this week without exporting to a spreadsheet.*

### Tiny / no-value

❌ **Bad:** *As a developer, I want to add an index on `orders.created_at` so queries are faster.*

Problems: persona is internal, value is technical, not Independent (depends on which queries).

✅ **Good (as constraint, not story):** Move to a Non-Functional Requirement attached to the relevant user-facing story:
> *The order history page must return p95 < 500 ms with 1M rows in the table.*

The engineer then adds the index as an implementation detail — the AC drove it.

### Epic disguised as a story

❌ **Bad:** *As a user, I want to manage my account, so that I can keep it up to date.*

Problems: not Small (it's an epic), not Testable (what does "manage" mean?).

✅ **Good (split):**
- *As a registered user, I want to change my display name, so others see the correct name.*
- *As a registered user, I want to update my email, so notifications go to the right place.*
- *As a registered user, I want to delete my account, so I can leave the service.*

### Vague benefit

❌ **Bad:** *As a manager, I want a dashboard, so I have visibility.*

✅ **Good:** *As a district manager, I want to see which of my stores missed their weekly sales target, so I can call the store manager Monday morning.*

## Non-functional requirements

NFRs (performance, security, accessibility, compliance) are **constraints**, not stories. Two acceptable patterns:

1. **Attach as AC to the relevant user-facing story** — preferred for NFRs that apply to one slice (e.g. "this page must be WCAG 2.2 AA").
2. **Codify in Definition of Done** for NFRs that apply to every story (e.g. "no `console.log` in production", "all queries logged").

If an NFR is a *user-visible* capability (e.g. "the app works offline"), then it can be a real story.

## Story titles

Title convention: **`<verb> <object>`** (5–8 words). Used in board columns, refinement agendas, sprint reviews.

✅ `Filter staffing report by date range`
✅ `Send password-reset email`
✅ `Show empty state for new districts`

❌ `Date stuff` (vague)
❌ `Implement the filter component using React Hook Form on the staffing report page` (a paragraph, not a title)

## Estimation

POs do **not** estimate. The Developers do (Scrum Guide 2020). The PO's job is to **make the story estimable** — clear enough context, AC, dependencies known, no hidden discovery.

Common estimation scales (pick one with the team, don't impose):

- **Story points** (Fibonacci: 1, 2, 3, 5, 8, 13). Relative effort, not time.
- **T-shirt sizes** (XS / S / M / L / XL). Lighter-weight; harder to chart.
- **Ideal days** (rare; conflates effort and capacity).
- **#NoEstimates** (count stories, slice to similar sizes).

If a story sizes above the team's "too big" threshold (often 8 points or L), split it. See `splitting.md`.

## What does a PO actually write on the card?

```markdown
# <Title (verb + object, 5–8 words)>

**As a** <persona>, **I want** <goal>, **so that** <benefit>.

## Acceptance criteria
[Gherkin scenarios — see acceptance-criteria.md]

## Notes
- Persona reference: <link or short context>
- Dependencies: <stories / systems / decisions>
- Links: <design, prior conversations, related stories>

## Open questions
- [ ] <question> — owner: <name>
```

Anything more than this and the card is doing the conversation's job.
