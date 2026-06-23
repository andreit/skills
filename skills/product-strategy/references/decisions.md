# Strategic decisions

Three artifact patterns the PM owns for strategic decisions:

1. **Opportunity assessment** (Cagan) — *"should we even build this?"*
2. **Build-vs-buy-vs-partner memo** — *"how should we acquire this capability?"*
3. **Six-page memo** (Bezos-style) — *"here is a decision proposal; please read silently first."*

All three share one principle: **pre-commit to kill criteria**.

## Pre-commitment to kill criteria

Before any non-trivial product investment, the team should write down:

- **Hypothesis** — if we do X, then Y will happen because Z.
- **Success criteria** — what would prove we were right? (Threshold + window.)
- **Kill criteria** — what would prove we were wrong? (Threshold + window.)
- **What we'll do next** in each case.

Without pre-commitment, every outcome becomes "directionally positive" and nothing ever ships or sunsets. This is the single most common reason teams fail to make strategic progress: they cannot kill anything.

```markdown
## Hypothesis
If we [X], then [metric] will [change] because [reason].

## Success criteria
We will consider this validated if [specific threshold] within [time window].

## Kill criteria
We will abandon / pivot if [threshold] is not met within [time window].

## What we'll do next
- If validated: <next step>
- If invalidated: <next step>
```

This block appears in **every** artifact in this skill where a build decision is implied.

## Opportunity assessment (Marty Cagan style)

For any non-trivial new product / feature, write a structured opportunity assessment before committing.

### The 10 questions

1. **Exactly what problem will this solve?** (Value)
2. **For whom do we solve it?** (Target segment / persona)
3. **How big is the opportunity?** (Market sizing, frequency, current alternatives)
4. **What alternatives exist now?** (Direct, indirect, status quo)
5. **Why are we best suited to do this?** (Right to win)
6. **Why now?** (Why this quarter, not next year, not last year)
7. **How will we go to market?** (See `gtm.md`)
8. **How will we measure success?** (Metrics, leading + lagging, with thresholds)
9. **What are the four risks?** (Value / usability / feasibility / viability — see `discovery.md`)
10. **What's our recommendation?** (Build / discover more / kill — with rationale)

### Recommendation options

The output is one of:

| Recommendation | When |
|---|---|
| **Build** | All four risks have reasonable answers; success metrics defined; kill criteria pre-committed. |
| **Discover more** | One or more risks unanswered; propose specific tests (concierge, prototype, interviews). |
| **Defer** | Strategic fit OK but timing is wrong (e.g. dependency not ready, market not ready). |
| **Kill** | Risk unacceptable; opportunity small; alternatives better. |

Most assessments should land on **discover more** or **defer**, not "build." If every assessment says "build", the team isn't being rigorous.

### Output

Use `assets/opportunity-assessment.md`.

## Build-vs-buy-vs-partner memo

When the team needs a *capability* (not a feature), there are usually three options:

| Option | When it fits | Cost | Time | Strategic value |
|---|---|---|---|---|
| **Build** | Capability is core differentiator; long-term moat | High capex (team, time) | Slow | High (own it) |
| **Buy** (acquire / license) | Capability is necessary but not differentiating; need it fast | Variable | Fast | Medium |
| **Partner** (integrate) | Capability is adjacent; partner has it; relationship is symbiotic | Low capex; ongoing rev share / integration | Fastest | Low (rent it) |

### The decision matrix

Score each option on multiple dimensions:

| Dimension | Build | Buy | Partner |
|---|---|---|---|
| **Strategic fit** (1–5) | | | |
| **Time to value** (1–5) | | | |
| **Total cost (3-year)** (1–5, 5 = cheapest) | | | |
| **Talent / capability we'd build** (1–5) | | | |
| **Risk of dependency** (1–5, 5 = lowest risk) | | | |
| **Customer / segment expansion** (1–5) | | | |
| **Total** | | | |

Scores are inputs, not verdicts. The narrative recommendation is what matters.

### When to build

- Capability is core to your strategic positioning.
- You have (or can hire) the talent.
- No mature partner / vendor exists.
- Long-term cost of building < ongoing cost of buying.
- You need to control IP / data flow.

### When to buy / license

- The capability exists from a mature vendor.
- Time-to-market is more important than long-term margin.
- Capability is necessary but not a differentiator (e.g. payment processing for most products).
- Cost of partner relationships is acceptable.

### When to partner

- Adjacent capability that you don't want to build or buy.
- Partner has distribution or customer access you lack.
- Symbiotic — both sides win measurably.
- You can switch partners if the relationship sours.

### Output

Use `assets/build-vs-buy.md`.

## Six-page memo (Bezos style)

For high-stakes strategic decisions, write a **narrative memo** instead of a deck:

- 6 pages max (some say 6, some say "as many as needed but make it tight").
- **Read silently** at the start of the meeting (20–30 minutes).
- Discussion follows the silent read.
- No bullets-only sections — write in prose.
- Sentences are claims, not statements. Each claim should withstand scrutiny.

### Why memos beat decks for decisions

- **Density** — a paragraph can convey what 5 bullets can't.
- **Causal reasoning** — "because" is hard to fit on a slide.
- **Forces clarity** — you can't hide thin thinking in dense prose.
- **Asynchronous** — readers can absorb at their own pace.
- **Replayable** — the artifact endures; the slides + verbal narration evaporate.

### Structure (6-page memo)

1. **Press release** (1 page) — write the launch announcement as if the project shipped. If it doesn't write itself, the idea isn't ready.
2. **FAQ** (1–2 pages) — the questions a thoughtful reader would ask. Anticipate.
3. **Diagnosis** (1 page) — what's actually going on (see `vision-strategy.md`).
4. **Proposal** (1–2 pages) — what we're recommending, why.
5. **Risks + alternatives** (1 page) — what could go wrong; what else we considered.
6. **Decision needed** (1/2 page) — who decides, what they're being asked.

This skill doesn't ship a fixed six-page-memo template (the format varies too much by context), but the structure above is the standard.

## Decision logs

For every significant decision, capture:

```markdown
| Date | Decision | Rationale | Owner | Reviewers | Reversible? |
|---|---|---|---|---|---|
| YYYY-MM-DD | <one-line decision> | <one-line why> | <name> | <names> | <yes / no / hard> |
```

**Why this matters:**
- Future you / future team won't remember why this was decided.
- New team members can read the history.
- Pattern-spotting — recurring bad decisions surface.
- Distinguishes reversible from irreversible (Bezos's "type 1 / type 2" decisions).

## Reversible vs irreversible (Bezos)

- **Type 1 (irreversible)** — pricing changes that grandfather customers; sunsetting a product; major rebrand; major architecture commitment. Decide slowly, with full review.
- **Type 2 (reversible)** — most product decisions. Decide fast; iterate.

A common failure is treating **Type 2 decisions as Type 1** — committees, weeks of debate, paralysis. Equally common: treating **Type 1 as Type 2** — shipping fast and discovering the decision can't be unwound.

The PM's first question on any significant decision: *"Is this Type 1 or Type 2?"*

## Anti-patterns

- ❌ **Building without an opportunity assessment.** Especially for new products / new categories.
- ❌ **All four risks marked "low".** Suspicious — likely under-considered.
- ❌ **Build-vs-buy with only "build" considered.** Falsely strategic.
- ❌ **Decisions without kill criteria.** Every result becomes "directionally positive."
- ❌ **Memo by committee.** One author, one perspective. Reviewers leave comments; author integrates.
- ❌ **Slide-based strategic decisions.** Slides hide thin thinking. Use memos.
- ❌ **Type 2 treated as Type 1.** Decision paralysis.
- ❌ **Type 1 treated as Type 2.** Unrecoverable mistakes.
- ❌ **No decision log.** History forgotten; mistakes repeated.
