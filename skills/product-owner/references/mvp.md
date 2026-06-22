# MVP scoping

The Minimum Viable Product is the **smallest thing you can ship that lets you learn whether your idea is worth pursuing** (Eric Ries, *The Lean Startup*). Note: *learn*, not *launch*. An MVP is an experiment, not a v1.

## Distinguishing MVP / MMF / MLP / walking skeleton

These get conflated. Pick the right one and name it explicitly.

| Term | What it is | Goal | Example |
|---|---|---|---|
| **MVP** — Minimum Viable Product | Smallest thing that **tests a risky assumption** with real users | Learning | Concierge MVP: humans do the work behind a fake button to validate demand. |
| **MMF** — Minimum Marketable Feature | Smallest thing you can **sell or launch publicly** | Revenue / market entry | The cancellation flow you can put on the pricing page. |
| **MLP** — Minimum Lovable Product | Smallest thing that **users would recommend** | Retention / NPS | Polished beyond functional, but still narrow. |
| **Walking skeleton** | Tiniest **end-to-end** slice with all layers wired up | De-risking integration / architecture | "Hello World" that hits the real DB, real auth, real CDN, real CI. |

If the user says "MVP", ask which one they mean. Usually they mean MMF.

## The riskiest-assumption-first method

The MVP scopes itself if you find the **riskiest assumption** and design the smallest experiment that tests it.

### Step 1 — list assumptions

Every feature idea bundles assumptions. Surface them.

> **Idea:** Add a "pause subscription" button.
> **Assumptions:**
> 1. Users who would cancel will pause instead. *(desirability)*
> 2. Pausing reduces churn vs. straight cancel. *(value)*
> 3. We can technically pause billing in Stripe without losing the customer record. *(feasibility)*
> 4. Support volume won't spike with "when does my pause end?" questions. *(viability)*
> 5. Users will resume after pause ends. *(value capture)*

### Step 2 — rank by risk

For each assumption, score on two axes:

- **Importance** — if this is wrong, does the idea fail? (1–5)
- **Evidence** — how much existing evidence supports it? (1–5; 1 = none, 5 = proven)

Risk = Importance × (6 − Evidence). Highest risk goes first.

| # | Assumption | Importance | Evidence | Risk |
|---|---|---|---|---|
| 1 | Users who would cancel will pause instead | 5 | 1 | 25 |
| 2 | Pausing reduces churn vs. cancel | 5 | 2 | 20 |
| 3 | Resume rate is high enough to matter | 4 | 1 | 20 |
| 4 | Support volume stays manageable | 3 | 3 | 9 |
| 5 | Stripe API supports this cleanly | 4 | 5 | 4 |

The MVP needs to test #1, #2, #3 — *not* build the full pause flow.

### Step 3 — design the smallest test

For each top-risk assumption, the smallest test could be:

- **Fake door** — put the button on the cancellation flow; if clicked, show "coming soon" and capture intent. Tests #1 in 1 week.
- **Concierge** — when a user clicks "pause", a support rep manually pauses billing via the admin tool. Tests #1, #2, #3 with no product build.
- **Wizard of Oz** — fully built UI, but a human is behind the curtain executing each pause.
- **Smoke test** — landing page / email campaign offering the feature; measure signups.
- **Prototype** — clickable Figma in a user interview.
- **Beta** — real build, shipped to ≤ 5% of users; measure cohort retention.

Pick the test that gives the most learning per unit effort. **The MVP is the smallest of these that answers the riskiest question.**

### Step 4 — pre-commit to learning criteria

Before building, write:

```markdown
## Hypothesis
If we [X], then [metric] will [change] because [reason].

## Success criteria
We will consider this validated if [specific threshold] within [time window].

## Kill criteria
We will abandon / pivot if [threshold] is not met within [time window].

## What we'll do next
- If validated: <next experiment or build>
- If invalidated: <next experiment or shelve>
```

Without pre-committed criteria, every result becomes "directionally positive" and nothing ever ships or sunsets.

## Dual-track discovery (Marty Cagan)

In a healthy product team, **discovery** and **delivery** run in parallel tracks:

- **Discovery track** — PO + designer + lead engineer probe risks (desirability, usability, feasibility, viability) on tomorrow's work.
- **Delivery track** — team builds today's validated work.

The MVP lives on the **discovery track**. By the time something hits the delivery backlog, the desirability + usability + feasibility + viability questions are already largely answered.

### The four risks (Cagan)

Every product idea carries four risks:

| Risk | Question | Owner | How to test |
|---|---|---|---|
| **Desirability** | Will customers want this? | PO / Designer / Researcher | Concierge, fake-door, customer interviews |
| **Usability** | Can customers figure out how to use it? | Designer | Prototype, usability testing |
| **Feasibility** | Can we build it with what we have? | Engineering | Spike, prototype |
| **Viability** | Does it work for the business (legal, finance, support, marketing, sales)? | PO + stakeholders | Stakeholder reviews, financial model |

Skip any of these and you'll find out at the worst time.

## What an MVP is **not**

- ❌ "v1" of the full product. (That's an MMF or just v1.)
- ❌ A buggy, broken slice of the final UI. (Quality of the *experience* matters; quality of the *scope* is what's minimal.)
- ❌ Something you commit to the public roadmap. (It's an experiment; experiments fail.)
- ❌ A way to skip writing AC. (MVPs have AC. They just cover a tiny scope.)

## Output format

When asked to define an MVP, produce:

```markdown
# MVP: <feature name>

## Outcome we're aiming for
<one sentence>

## Assumptions and risks
1. <assumption> — Importance: <1-5>, Evidence: <1-5>, Risk: <score>
2. ...

## Riskiest assumption to test
<#X above>

## MVP design
**Type:** <fake-door / concierge / Wizard of Oz / smoke / prototype / beta>
**Scope:** <what we build / fake / hide>
**Out of scope for the MVP:** <what we deliberately leave for later>

## Hypothesis
If we <do X>, then <metric> will <change> because <reason>.

## Success criteria
Validated if <threshold> within <window>.

## Kill criteria
Abandon if <threshold> not met within <window>.

## Acceptance criteria
<Gherkin or checklist — the MVP is still a real piece of work>

## What we'll do with each outcome
- Validated → <next step>
- Invalidated → <next step>

## Open questions
- [ ] <question>
```

## Lean Canvas pointer

For new-product / new-line scoping (not single-feature MVPs), Ash Maurya's **Lean Canvas** is a one-page tool that surfaces problem, customer segments, unique value proposition, solution, channels, revenue / cost, key metrics, and unfair advantage. It's a Product Manager artifact more than a PO artifact — surface it as a reference if the user's question is broader than a single feature, but don't draft one from inside this skill (hand off to a future `product-manager` skill).
