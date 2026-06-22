# OKRs (Objectives and Key Results)

Created by **Andy Grove** at Intel, popularized by **John Doerr** at Google and via *Measure What Matters*. OKRs are a goal-setting framework — **not** a project tracker, **not** a KPI dashboard, **not** a performance-review tool.

## Structure

```
Objective:  [What we want to achieve — qualitative, inspiring]
  KR 1:     [Measurable result — quantitative, time-bound]
  KR 2:     [Measurable result — quantitative, time-bound]
  KR 3:     [Measurable result — quantitative, time-bound]
  (3–5 KRs total; more than 5 = unfocused)
```

**As a sentence:** *"I will [Objective] as measured by [KR1, KR2, KR3]."*

### Objective

- **Qualitative** (no numbers).
- **Inspiring** — recruits effort.
- **Significant** — moves the needle, not BAU.
- **Action-oriented** — verb-forward.
- **Time-bound** — usually a quarter.

Examples:
- ✅ *"Become the obvious choice for privacy-conscious analytics teams."*
- ✅ *"Make first-week activation the strongest in our category."*
- ❌ *"Improve product."* (Vague.)
- ❌ *"Ship the new dashboard."* (That's a task, not an outcome.)

### Key Results

- **Measurable** — a number with a clear "yes I hit it" / "no I didn't" test.
- **Time-bound** — usually the quarter.
- **Aggressive yet realistic** — stretches, not absurd.
- **Outcome-shaped, not output-shaped** — *not* "ship X", but "X drives Y measurable change."
- **3–5 per Objective** — more is unfocused.
- **Include current baseline** — "increase from 22% to 30%", not just "to 30%".

Examples:
- ✅ *"Increase first-week activation rate from 22% to 30%."*
- ✅ *"Reduce voluntary monthly churn from 4.5% to 3.0%."*
- ✅ *"Grow privacy-conscious segment from 12% to 20% of new ARR."*
- ❌ *"Launch the new onboarding."* (Task, not outcome.)
- ❌ *"Improve activation."* (No target; no baseline.)
- ❌ *"Activation rate of 30%."* (No baseline — can't tell if it's a stretch.)

## Three OKR types

### Committed OKRs

You **must** hit these. Failure is a serious problem requiring a post-mortem. Score: expected 100%.

Examples: regulatory deadlines, contractual commitments, security baselines.

### Aspirational OKRs (Moonshots)

You **stretch** for these. 60–70% achievement is considered success. Encourages ambition.

Examples: market-share gains, new market entry, breakthrough metric improvements.

### Learning OKRs

When **what you'll learn** is the most valuable outcome. Used when the team genuinely doesn't know how to move a metric.

> *Objective: Understand why second-week motivation drops.*
> *KR1: Interview 12 churned users about week-2 experience.*
> *KR2: Identify top 3 motivation-drop patterns; quantify each with usage data.*
> *KR3: Ship 2 test variants and measure motivation lift.*

Learning OKRs **feed** committed / aspirational OKRs in the *next* cycle.

## Top-down vs bottom-up

- **Top-down (cascading)** — leadership sets top-level OKRs; teams pick KRs that ladder up. Good for alignment.
- **Bottom-up** — teams propose OKRs that aggregate to org-level outcomes. Good for ownership.

Doerr recommends **~50/50 mix** — about half of every team's OKRs are cascaded, half are bottom-up. Pure top-down kills agency; pure bottom-up loses alignment.

## F.A.C.T.S. (Doerr's benefits)

- **F**ocus — small set of priorities.
- **A**lignment — every layer ladders up.
- **C**ommitment — public, owned.
- **T**racking — regular check-ins; visible progress.
- **S**tretching — beyond BAU.

If your OKRs don't deliver F.A.C.T.S., they're not really OKRs.

## OKR vs KPI

| | **OKR** | **KPI** |
|---|---|---|
| **Measures** | Change | Health |
| **Cadence** | Quarterly | Continuous |
| **Behavior** | Stretches the team | Keeps the lights on |
| **Example** | "Increase activation from 22% to 30%." | "Activation rate (current: 22%)." |
| **Failure mode** | Sandbagging | Watermelon (green on top, red inside) |

A common confusion: putting a **KPI** as a **KR**. KPIs are continuously monitored health metrics. KRs are *changes* to those metrics within a period.

❌ KR: *"Maintain uptime ≥ 99.9%."* (KPI dressed as KR.)
✅ KR: *"Reduce p95 latency from 800ms to 400ms."* (Real change.)

(There are legitimate cases — e.g. a new product whose KPI baseline is 0 — but treat them as exceptions.)

## Grading

At end of cycle, grade each KR on **0.0–1.0**:

- **0.7–1.0** — green (success).
- **0.4–0.6** — yellow (partial).
- **0.0–0.3** — red (failure).

Objective score = average of its KR scores.

For **aspirational OKRs**, 0.7 is excellent (you stretched). For **committed OKRs**, 1.0 is expected.

Grading happens **publicly**. The grade matters less than the conversation it triggers.

## Cadence

- **Quarterly OKRs** — the default. Long enough to move a metric; short enough to react.
- **Annual OKRs** — typically only at company-wide level.
- **Mid-quarter check-in** — week 6. Re-baseline if KR is unreachable due to changed conditions (not because it's hard).
- **End-of-quarter grading + retro** — week 13. Set next quarter's OKRs.

## OKRs and compensation

**Doerr is explicit:** OKRs should be **decoupled from compensation**. Tying OKR grades to bonuses breeds sandbagging — teams set easy OKRs to ensure full payout. Use OKRs to drive ambition; use other mechanisms (peer review, manager judgement) for compensation.

## Common mistakes

| Mistake | Fix |
|---|---|
| **Too many OKRs** | Cap at 3 Objectives × 3–5 KRs per team per quarter. |
| **KRs are tasks** ("Launch the dashboard") | Re-frame as outcomes ("Dashboard drives X% lift in metric Y"). |
| **No baseline in KRs** | Add "from X to Y". |
| **Sandbagging** (KRs that are too easy) | Mid-quarter check; aspirational labeling; grade publicly. |
| **BAU OKRs** ("Maintain uptime ≥ 99.9%") | Move to KPI; OKR should be *change*. |
| **Cascade theater** (rewording org OKRs verbatim) | Each team translates the cascade into team-relevant KRs. |
| **OKR-as-compensation** | Decouple. Doerr says so explicitly. |
| **KPI-as-KR** | KRs measure *change* within a period; KPIs measure *health* continuously. |
| **OKR-as-strategy** | OKRs are *goals*. Strategy is the diagnosis + policy that *produces* OKRs. See `vision-strategy.md`. |
| **No mid-quarter check-in** | Schedule one at week 6. |

## Example sets

### Company OKR

> **Objective:** Reach product-market fit in the privacy-conscious analytics segment.
> - KR1: Grow privacy-conscious segment from 12% to 25% of new ARR.
> - KR2: NPS in privacy-conscious segment ≥ 50 (baseline: 32).
> - KR3: 3 reference customers willing to be public case studies.

### Product team OKR (cascades from company)

> **Objective:** Become the obvious choice for privacy-conscious teams.
> - KR1: Self-serve trial → paid conversion in segment from 6% to 12%.
> - KR2: Week-1 activation in segment from 22% to 35%.
> - KR3: Reduce time to first insight from 18 min to under 5 min.

### Learning OKR (when you don't know how)

> **Objective:** Understand why privacy-conscious teams churn in month 3.
> - KR1: Interview 15 month-3 churners; categorize reasons.
> - KR2: Identify top-3 churn signals in product usage data.
> - KR3: Ship 2 retention experiments; report results.

## Output format

Use `assets/okrs-quarterly.md`. Run `scripts/okr-check.sh <file>` after drafting.

## Anti-patterns

- ❌ **Setting OKRs as a calendar exercise.** OKRs should follow strategy. No strategy → no OKRs worth setting.
- ❌ **Same OKRs every quarter.** That's a KPI dashboard, not OKRs.
- ❌ **20 OKRs.** Cap at 3 × team × quarter.
- ❌ **Tying OKRs to bonuses.** Decouple — Doerr is explicit.
- ❌ **No check-ins.** Set-and-forget OKRs fail silently.
