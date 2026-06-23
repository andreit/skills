# Vision and strategy

These two artifacts are constantly confused. They are different documents serving different purposes.

| | **Product vision** | **Product strategy** |
|---|---|---|
| **Question** | Where are we headed? | How will we get there? |
| **Horizon** | 2–5 years | 6–18 months |
| **Form** | Inspirational, narrative | Diagnostic, prescriptive |
| **Owner** | Head of Product / CEO | Product Manager (per product) |
| **Changes** | Rarely (once a year at most) | Quarterly to twice yearly |
| **Audience** | Whole org + customers | Product team + key stakeholders |

A vision without strategy is wishful thinking. A strategy without vision is a to-do list.

## Product vision (Marty Cagan)

A product vision describes the **future you are trying to create** and **the impact that future has on the lives of your customers**. It's:

- **Customer-centric** — describes the customer's life, not the company's quarterly numbers.
- **Compelling** — recruits engineers, designers, partners.
- **Stable** — doesn't change with each leadership pivot.
- **Big enough to be inspiring** — but not so vague it can mean anything.
- **A 2–5 year horizon** — far enough to require ambition, close enough to be credible.

### Vision template (1 page)

```markdown
# <Product> vision

## In the future…
<2–5 sentences describing the world we are creating. Customer-centric.
What is different about the customer's life when this future exists?>

## Target customer
<Specific segment / persona. Not "everyone".>

## Problem we solve
<The deep, durable problem — not a feature gap.>

## What makes this hard
<Why hasn't this been done? Why are we the ones to do it?>

## Principles
<3–5 product principles that guide trade-offs. E.g. "Speed over features."
"Privacy over personalization." "Single-player before multi-player.">

## What we will NOT be
<Crucial. Names the temptations we will resist.>

## A day in the customer's life, 2 years from now
<A short narrative — wake up, encounter the product, what's different?>
```

Template: `assets/vision-memo.md`.

### Visions that fail

- "We will be the leading platform for X." (Inward-looking; not customer-centric.)
- "We will use AI to revolutionize Y." (Solution in the vision.)
- "We will have 1M users by 2027." (That's a goal, not a vision.)
- "Whatever the CEO says this quarter." (Not stable.)

## Product strategy (Richard Rumelt, *Good Strategy / Bad Strategy*)

Rumelt's "kernel of good strategy" has three parts:

### 1. Diagnosis

A clear-eyed assessment of what is going on. Not a list of problems — a *judgement* about what the situation actually is.

> "Our customers churn at 8% monthly. Interviews show 60% of churners cite confusion in week 2 — they understand week 1 but can't connect it to long-term value. We're losing the second-week motivation, not failing to onboard."

A diagnosis is **opinionated**. It says *"the issue is X, not Y"* and rules things out.

### 2. Guiding policy

The overall approach for dealing with the diagnosis. Not the actions — the principle that constrains them.

> "We will invest in the week-2 milestone moment, not the week-1 onboarding. Every team's next quarter prioritizes work that strengthens motivation between day 8 and day 14."

A guiding policy **rules things out** as much as it rules things in.

### 3. Coherent actions

The set of feasible, coordinated actions that follow from the policy. Reinforce each other. Not a wish list.

> "1. Personalized progress email at day 7. 2. In-app milestone celebration. 3. 'Connect to your goal' setup step moved from day 1 to day 8. 4. Pause onboarding new acquisition channels that funnel low-intent users."

Coherent means: the actions **reinforce each other** and conflict with the things they should conflict with (lower-priority work gets de-funded).

### Strategy template

```markdown
# <Product> strategy — <quarter / period>

## Diagnosis
<What is actually going on. Be opinionated. Cite evidence.>

## Guiding policy
<Our overall approach. What we will do — and what this rules out.>

## Coherent actions
1. <Action 1>
2. <Action 2>
3. <Action 3>
<3–7 actions. Each should follow from the policy.>

## Where to play / how to win
<Which segments, channels, geographies are in scope. Which are out.>

## Choices made
| Choice | Alternative | Why we chose this |
|---|---|---|
| <…> | <…> | <…> |

## Choices declined
- <Thing we are saying NO to and why>

## Open questions
- [ ] <decision needed> — owner: <name>
```

Template: `assets/strategy-memo.md`.

## Strategy ≠ goals ≠ tactics

A frequent confusion:

- **Strategy** — the diagnosis + guiding policy + coherent actions (Rumelt). "We will win by being the only privacy-respecting analytics tool."
- **Goals (OKRs)** — measurable outcomes the strategy seeks. "Grow privacy-conscious segment from 12% to 25% of revenue this quarter." See `okrs.md`.
- **Tactics** — specific actions executed within the strategy. "Launch on Product Hunt next Tuesday."

If you can't tell whether something is strategy or goal or tactic, ask: **"Could a competitor copy this?"** Strategy is hard to copy (it's a coherent set of choices). Tactics are easy to copy. Goals are common knowledge.

## "Bad strategy" patterns (Rumelt)

- **Fluff** — abstract words that say nothing ("synergistic value creation").
- **Failure to face the challenge** — diagnosis missing or sugar-coated.
- **Mistaking goals for strategy** — "Our strategy is to be #1." That's a goal.
- **Bad strategic objectives** — too many priorities, internally contradictory, impossible to verify.
- **Template strategy** — using a framework (SWOT, Porter's 5) without thinking.

## Vision → strategy → OKR → backlog hand-off chain

```
Vision (2–5 yr)
  ↓ informs
Product strategy (6–18 mo) — diagnosis + guiding policy + coherent actions
  ↓ informs
OKRs (quarter) — measurable outcomes
  ↓ informs
Roadmap themes (Now / Next / Later) ← handoff to product-backlog skill
  ↓
Epics → Stories → AC ← product-backlog does this
```

The PM produces the top three layers. The PO operationalizes from "roadmap themes" downward.

## Anti-patterns

- ❌ **Vision-as-strategy.** "Our strategy is to delight customers." That's a vision (and a vague one).
- ❌ **Strategy-by-template.** SWOT analysis is not a strategy; it's a worksheet.
- ❌ **Strategy without choices declined.** If the strategy doesn't say what you're *not* doing, it's a wish list.
- ❌ **Reissuing last quarter's plan as "strategy."** Strategy changes when the diagnosis changes.
- ❌ **Vision drift.** Changing the vision every quarter erodes trust. If it really changes, name the trigger.
- ❌ **PM writing strategy alone.** Pressure-test with engineering + design + sales + finance.
- ❌ **Confusing goals and strategy.** "Reach 1M MRR" is a goal. "Reach 1M MRR by dominating the SMB segment via PLG" begins to be strategy.
