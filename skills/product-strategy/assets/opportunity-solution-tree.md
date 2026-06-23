# Opportunity Solution Tree — <outcome>

**Owner:** <PM name>
**Trio:** <PM name>, <Designer name>, <Engineering Lead name>
**Last updated:** YYYY-MM-DD
**Revision:** v__
**Linked OKR / strategy:** <link>

---

## Prerequisites (Torres — DO NOT skip)

- [ ] **Theory of target customer + value proposition** documented (link: `lean-canvas.md` / `value-proposition-canvas.md`).
- [ ] **Outcome clearly defined** (one product outcome, measurable, has a target).
- [ ] **At least 3–4 story-based customer interviews completed** (link: interview notes / insight repo).

If any prerequisite is missing, **do not build the OST**. Produce the missing artifact first.

---

## Outcome (top of tree)

<Single product outcome. Not "outcomes plural". Has a baseline and a target.>

> **<Increase / Decrease> [metric] from [baseline] to [target] by [date].**

Examples:
- *Increase first-week activation from 22% to 30% by end of Q3.*
- *Reduce voluntary monthly churn from 4.5% to 3.0% by end of FY.*

**Why this outcome:** <one-line rationale; links to strategy>

---

## Opportunity space

<Each opportunity is a customer **need / pain / desire**. NOT a feature. Test: "is there more than one way to address this?" — if only one way, it's a solution.>

```
Outcome: <as above>
│
├─ Opportunity 1: "<customer need / pain / desire, in their own words>"
│  Evidence: P1, P3, P7 — see interview notes
│  Importance: H / M / L  ·  Satisfaction with alternatives: H / M / L
│  Sizing: <# customers affected per period>
│  │
│  ├─ Opportunity 1a: "<sub-opportunity>"
│  │  Evidence: P3, P5
│  │
│  └─ Opportunity 1b: "<sub-opportunity>"
│     Evidence: P1, P7
│
├─ Opportunity 2: "<…>"
│  Evidence: P2, P4, P5
│  ...
│
└─ Opportunity 3: "<…>"
   Evidence: P6, P8
   ...
```

---

## Target opportunity (pick ONE per cycle)

<Per Torres: work on one small opportunity at a time. Compare-and-contrast happens at the *solution* level.>

**Target:** <Opportunity X>

**Why this one:**

- **Opportunity sizing:** <# customers × frequency>
- **Market factors:** <competitive differentiation / category implications>
- **Company factors:** <strategic fit / mission alignment>
- **Customer factors:** <importance × dissatisfaction with current alternatives>

---

## Solutions for the target opportunity

<Brainstorm 3+ solutions for the target opportunity. We'll test, not pick yet.>

```
Target opportunity: <…>
│
├─ Solution A: <…>
│  │
│  ├─ Assumption test 1: <type — interview / fake door / prototype / smoke / concierge / A/B>
│  │  Hypothesis: <if X, then Y>
│  │  Success: <threshold>
│  │  Kill: <threshold>
│  │  Owner: <name>  ·  Status: planned / running / complete  ·  Result: <…>
│  │
│  └─ Assumption test 2: <…>
│
├─ Solution B: <…>
│  │
│  └─ Assumption test 1: <…>
│
└─ Solution C: <…>
   │
   └─ Assumption test 1: <…>
```

---

## Assumption test backlog

| # | Solution | Risk category | Test type | Owner | Status | Result |
|---|---|---|---|---|---|---|
| 1 | A | Desirability | Fake door | <name> | <…> | <…> |
| 2 | A | Feasibility | Spike | <name> | <…> | <…> |
| 3 | B | Usability | Prototype + 5 users | <name> | <…> | <…> |
| 4 | C | Viability | Stakeholder review | <name> | <…> | <…> |

Risk categories: Desirability · Usability · Feasibility · Viability · Ethical

---

## Synthesis from latest interviews

**Cycle ending:** YYYY-MM-DD
**Interviews this cycle:** P9, P10, P11, P12

### What changed in the opportunity space

- <New opportunity surfaced> — added under <branch>
- <Opportunity reframed> from <old> to <new>
- <Opportunity removed> — not validated in recent interviews

### What we still don't know

- [ ] <gap> — schedule interviews with <segment>

---

## Hand-off to product-backlog

When a solution survives assumption testing and is ready to build:

1. Promote the solution to an **epic** on the PO side (`epic.md`).
2. Carry the outcome forward as the epic's success metric.
3. Reference this OST node in the epic.
4. The PO breaks the epic into stories.

---

## Revision history

| Date | Cycle (interviews) | Major changes |
|---|---|---|
| YYYY-MM-DD | <P1–P4> | Initial draft |
| YYYY-MM-DD | <P5–P8> | Added Opportunity 3; reframed Opportunity 1 |
| YYYY-MM-DD | <P9–P12> | Picked target opportunity; added 3 solutions |
