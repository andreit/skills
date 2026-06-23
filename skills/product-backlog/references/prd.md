# PRDs (Product Requirements Documents)

A PRD captures **what** we're building and **why** in one place so engineering, design, QA, support, and stakeholders can align before work starts. Modern PRDs are short, structured, and live alongside the work — not 30-page Word docs.

## One-pager vs full PRD

Default to the **one-pager**. Escalate to a full PRD only when the scope demands it.

| | **One-pager** | **Full PRD** |
|---|---|---|
| Length | 1 page (300–600 words) | 2–6 pages |
| Audience | Team + 1–2 stakeholders | Multiple teams, leadership, compliance |
| Scope | Single feature, 1–4 weeks | Multi-team feature, release, regulated change |
| Sections | Problem / Users / Goals / Non-goals / Solution sketch / Success metrics / Open questions / Risks | One-pager + personas, journeys, NFRs, dependencies, rollout, analytics |
| Template | `assets/prd-one-pager.md` | `assets/prd-full.md` |

If you can't fit it on a page, that's signal to either (a) split the feature, or (b) escalate to full PRD.

## The one-pager structure

```markdown
# <feature name>

## Problem
1–3 sentences: what user / business pain does this address?

## Why now
1–2 sentences: why is this the right thing this quarter? (Market shift, regulation, dependency unblocked, etc.)

## Goals
- Outcome 1 (measurable)
- Outcome 2

## Non-goals
- Thing we're explicitly NOT doing
- Thing we'll consider in v2

## Users
- Primary persona + JTBD
- Secondary personas (if any)

## Solution sketch
2–5 sentences describing the user flow at a high level. Link to designs if they exist. *No implementation detail.*

## Success metrics
- Primary metric: <name + target + window>
- Guardrail metric: <name + acceptable range>

## Open questions
- [ ] <question> — owner: <name> — needed by: <date>

## Risks
- <risk> — mitigation: <how>

## Out of scope (explicitly)
- <thing>
```

## The full PRD structure (additions)

When the one-pager isn't enough, the full PRD adds:

```markdown
## Personas
Full persona profiles (link to persona library if it exists).

## User journey
Step-by-step flow with decision points; mark new vs existing steps.

## Functional requirements
Numbered list. Each is a candidate epic or story.

## Non-functional requirements
- Performance: <budgets>
- Accessibility: <standard, e.g. WCAG 2.2 AA>
- Security: <auth model, data classification, threats considered>
- Compliance: <GDPR / HIPAA / SOC 2 considerations>
- Localization: <languages, RTL, currency, date formats>
- Platform support: <browsers, mobile OS minimums>

## Dependencies
- System / team / vendor we rely on; owner; SLA.

## Rollout plan
- Feature flag? Beta cohort? Geo rollout? Day-1 % traffic?
- Communication: blog post / changelog / sales enablement?

## Analytics / instrumentation
- Events to fire (name + schema).
- Dashboards / queries that must exist before launch.

## Support readiness
- Help-center articles needed.
- Runbook for the on-call.
- Escalation path for edge cases.

## Decisions log
| Date | Decision | Why | Owner |
|---|---|---|---|
| YYYY-MM-DD | … | … | … |
```

## What modern PRDs look like (Linear / Lenny / Shape Up)

The 2010s 30-page PRD is dead. The current norm in good product orgs:

- **Linear / Notion-style:** Markdown one-pagers checked into the issue tracker. Live and editable.
- **Lenny Rachitsky / Substack PMs:** Problem → why now → goals → user → walkthrough → open questions, often with embedded video walkthroughs.
- **Shape Up (Basecamp):** Two-tier — *Pitch* (the appetite-bounded problem + solution shape, ≤ 6 weeks of work) and *Cycle* (the team executes; PM steps back). Pitches are written in Markdown, often with hand-drawn sketches.

Common thread: **short, opinionated, owns the why, leaves the how to the team.**

## What NEVER goes in a PRD

- ❌ **Mockups as the spec.** Mockups illustrate; AC specify. The PRD references mockups; it doesn't *replace AC with* mockups.
- ❌ **Implementation mandates.** "Use Redis." "Use Server Components." Stay out of the engineering decision.
- ❌ **Estimates / sprint plans.** The Developers estimate (Scrum Guide). The PO does not.
- ❌ **People-management content.** Who's working on what, capacity, vacation. Belongs in a sprint plan, not a PRD.
- ❌ **Walls of historical context.** A PRD documents the *current* decision. History goes in a decisions log, not the body.
- ❌ **Hidden assumptions.** Surface them in `## Risks` or `## Open questions`.
- ❌ **Vague success metrics.** "Improve engagement" → measure what, by how much, observed where, within what window.
- ❌ **Non-goals omitted.** A missing `## Non-goals` section is the #1 source of scope creep.

## Writing tips

- **Outcome-driven titles.** Not *"Add cancellation flow"* → *"Self-serve cancellation reduces refund tickets 50%."*
- **Active voice and a single author.** "I propose…" / "The team will…" — not "It is proposed…".
- **Numbers, not adjectives.** "Improve search" → "Top-10 search relevance ≥ 70% on the QA query set."
- **Link, don't embed.** Designs, prototypes, prior research → links. Keep the PRD scannable.
- **Date-stamp it.** Add `Last updated: YYYY-MM-DD` so readers know the document is current.
- **One author / owner.** PRDs by committee read like PRDs by committee. Name the accountable PO.

## PRD lifecycle

1. **Draft** — PO writes, marked `Status: Draft`. Open questions ≫ answers.
2. **Review** — circulate to design / eng lead / 1–2 stakeholders. Walk through synchronously.
3. **Approved** — open questions resolved or explicitly deferred. `Status: Approved`. Ready for refinement.
4. **In flight** — work is happening. Update only with newly-discovered information, not opinion changes.
5. **Shipped** — `Status: Shipped`, link to the actual outcome metrics. Archive but don't delete.

## When to skip the PRD

- Single-story bug fix.
- Trivial copy change.
- Internal-only operational task.

Default heuristic: if the work crosses **>1 sprint OR >1 contributor OR >1 stakeholder OR >1 surface**, write a PRD. Otherwise a well-formed story is enough.
