# Anti-patterns

The most common ways product-owner work goes wrong, and how to recover. Read this when you notice yourself drifting.

## Story / AC anti-patterns

### Solution in the story

❌ *"As a user, I want a React modal with a Material UI date picker so I can choose dates."*
Fix: Strip implementation. *"As a district manager, I want to filter the staffing report by date range, so I can compare weeks."*

### Persona is "a user"

❌ *"As a user, I want to log in."*
Fix: Pick the specific persona. *"As a returning customer with a saved password, I want to log in via email + password, so I can pick up where I left off."*

### Vague AC

❌ *"Make it intuitive."* / *"Should be fast."* / *"Mobile-friendly."*
Fix: Measure. *"First Contentful Paint p95 < 1.5 s on mid-tier mobile, 4G."* / *"Layout passes axe-core on 320×568, 768×1024, 1440×900 viewports."*

### Mockup-as-spec

❌ Story with no AC; PRD says "see Figma link".
Fix: Mockups illustrate; AC specify. Write the AC; reference the mockup for visual fidelity.

### Story with one happy-path AC

❌ AC covers only the success case; sad path and edge cases left for engineering to discover.
Fix: Always cover happy + sad + at least one edge per story. See `acceptance-criteria.md`.

### Mega-story disguised as small

❌ *"As a user, I want a settings page."* (Three weeks of work, six personas.)
Fix: Split via SPIDR. See `splitting.md`.

### AC that duplicates the story

❌ Story: *"As a manager, I want to filter the report."* AC: *"User can filter the report."*
Fix: AC must add detail the story doesn't. Specify *what* filters, *what* values, *what* happens on invalid input.

## Backlog / prioritization anti-patterns

### Everything is Must

❌ MoSCoW backlog with 90% Musts.
Fix: Force the conversation. "If we could only ship 3 of these, which 3?"

### RICE with made-up Reach

❌ All Reach values are round numbers the PO invented.
Fix: Use analytics, run a quick survey, or write `[TBD — needs data]` and rank-by-confidence-band instead.

### Priority-by-loudest-stakeholder

❌ Backlog order matches whoever emailed most recently.
Fix: Adopt a framework (RICE / MoSCoW / WSJF) and document the rationale per item. When a stakeholder pushes, run their request through the framework.

### Backlog of 500 items

❌ Lots of items in `Later`, none ever ship.
Fix: Cap the backlog at ~3 sprints of "ready" + ~3 quarters of "candidate". Anything beyond is wishful; archive it.

### Skipping prioritization rationale

❌ Items ranked 1–20 with no `Rationale` column.
Fix: Mandate rationale per item. A rank without rationale is unmaintainable.

## PRD anti-patterns

### Implementation mandates in the PRD

❌ "Use Redis." "Use Server Components." "Build a microservice."
Fix: Describe the *what* and *why*; let engineering choose the *how*.

### Missing "Non-goals"

❌ PRD has only goals.
Fix: Always include explicit non-goals. They prevent scope creep more than goals enable progress.

### Vague success metrics

❌ "Improve engagement."
Fix: Measure what (DAU / WAU / retention / etc.), by how much (+10%), observed where (logged-in users, US region), within what window (8 weeks post-launch).

### PRD with no open questions

❌ "Everything is decided."
Fix: Suspicious. Almost no real PRD has zero unknowns. If you genuinely have none, say so and date-stamp it.

### PRD-by-committee

❌ Multiple authors, no single owner, contradicting sections.
Fix: One PO is the owner. Inputs welcome; the document has a single author.

## Definition-of-Ready / Done anti-patterns

### DoR as a PO weapon

❌ PO uses DoR to veto stories the team wants to work on.
Fix: DoR is a *shared* bar set by the team. PO facilitates; doesn't dictate.

### DoD that's never verified

❌ "Tests pass" on the DoD; team doesn't actually check.
Fix: Automate everything in the DoD that can be automated. The DoD is a *promise*, not aspiration.

### Per-story DoDs

❌ Each story has its own "done" criteria.
Fix: That's AC, not DoD. DoD applies to all stories on the team.

### 40-item DoR

❌ Every past failure became a DoR item; nothing ever passes.
Fix: Cut. Keep only items that have prevented a real failure in the last 6 months.

## Discovery / MVP anti-patterns

### MVP = "v1"

❌ MVP scope = the full product, just buggier.
Fix: MVP tests a *risky assumption*. The smallest thing that lets you learn. Often a concierge / fake-door / smoke test — not a buggy v1.

### No kill criteria

❌ "We'll see how it does."
Fix: Pre-commit. *"If signup conversion isn't >5% in 4 weeks, we shelve this."* Otherwise every result becomes "directionally positive."

### Hiding assumptions

❌ PRD reads as confident; assumptions are implicit.
Fix: Write the assumptions out; rank by risk; pick the riskiest to test first. See `mvp.md`.

### Discovery without delivery

❌ PO spends a quarter on discovery; nothing ships.
Fix: Dual-track — discovery and delivery run in parallel. If the team isn't shipping, something's miscalibrated.

## Roadmap anti-patterns

### Gantt-as-roadmap

❌ Specific features promised on specific dates the team can't predict.
Fix: Now / Next / Later, themes not features. See `roadmap.md`.

### Roadmap as wish list

❌ "Maybe AI / blockchain / VR in Later."
Fix: If it's in Later, it has to plausibly enter Next within 2–3 quarters. Otherwise archive.

### No "Won't" column

❌ Roadmap only lists yeses.
Fix: Saying no is the most valuable part of a roadmap. Add a "Won't" column with a revisit date.

### One roadmap for all audiences

❌ Engineering-detail roadmap published to customers.
Fix: Different fidelity per audience. Base roadmap + cuts.

## Refinement / handoff anti-patterns

### Throw-over-the-wall handoff

❌ Devs first see the story when pulling it into a sprint.
Fix: Refine in batches before each sprint. Devs should have seen every committed story at least once before sprint planning.

### PO absent mid-sprint

❌ Question raised Monday; PO replies Thursday; story slips.
Fix: Be reachable. If you're going to be out, designate a backup.

### PO over-present mid-sprint

❌ Devs can't make any decision without PO sign-off.
Fix: Empower the team. The PO writes "what's negotiable" so devs can decide.

### Mid-sprint scope injection

❌ Stakeholder demands a change; PO adds work without removing anything.
Fix: Per Scrum Guide 2020, scope may be **renegotiated** — that means trading, not adding.

## PO vs PM boundary (the most important meta-anti-pattern)

The PO and PM roles overlap, especially in small orgs where one person does both. When in doubt about who owns what:

| Question | PO (this skill) | PM (separate skill — out of scope here) |
|---|---|---|
| *Should we even build this?* | ❌ Hand off | ✅ |
| *What's the smallest valuable slice?* | ✅ | (collaborate) |
| *How do we price this?* | ❌ Hand off | ✅ |
| *What's our positioning vs competitor X?* | ❌ Hand off | ✅ |
| *Write a user story.* | ✅ | (rarely; PMs may delegate) |
| *Write AC for this story.* | ✅ | ❌ |
| *What are our Q3 OKRs?* | ❌ Hand off | ✅ |
| *Rank these 30 stories.* | ✅ | (collaborate) |
| *Should we sunset feature Y?* | ❌ Hand off | ✅ |
| *Define the MVP.* | ✅ | (collaborate) |
| *Plan the GTM launch.* | ❌ Hand off (PM owns; PO contributes the release plan) | ✅ |
| *Draft a competitive teardown.* | ❌ Hand off | ✅ |

**Rule of thumb:** the PO owns the **backlog**; the PM owns the **strategy that points to a backlog**. Don't drift across this line — when asked something out of PO scope, name it and offer to draft a *framing* of the question rather than answering it.

## When you catch yourself drifting

If mid-task you notice yourself:

- Writing implementation details into AC → strip them; rewrite as behavior.
- Inventing a number or persona → replace with `[TBD — open question: …]`.
- Composing a strategy → stop; flag for PM hand-off; draft a framing instead.
- Estimating → stop; estimation is for Developers.
- Writing a 30-page PRD → stop; carve it into a one-pager + open questions; escalate to full PRD only if scope demands.
- Promising a date → re-cast as a theme with confidence band.

The PO discipline is mostly about **what not to do**. Stay narrow; the value of the role comes from going deep on backlog quality.
