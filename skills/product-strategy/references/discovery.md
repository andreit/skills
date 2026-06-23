# Discovery

**Continuous discovery** is the practice of weekly contact with customers + frequent assumption testing in service of a desired outcome (Teresa Torres, *Continuous Discovery Habits*). It is **not** a phase ("we did discovery, now we deliver") — it runs in parallel with delivery, forever.

## The product trio

Discovery is done by three roles, not one:

- **Product Manager** — owns *value* and *viability* risk; sets the outcome; ranks opportunities.
- **Product Designer** — owns *usability* risk; runs interviews + prototype tests; owns customer experience.
- **Engineering Lead** — owns *feasibility* risk; sizes solutions; runs technical spikes.

If only one person is doing discovery (e.g. PM alone), the four risks are systematically under-covered. Mention the trio when the user is solo and recommend pulling in the missing roles.

## The four big risks (Marty Cagan, *Inspired*)

Every product idea carries four risks. Tackle the riskiest first.

| Risk | Question | Owner | How to test |
|---|---|---|---|
| **Value** | Will customers buy / use it? | PM (with researcher / designer) | Concierge MVP, fake door, customer interviews, smoke test. |
| **Usability** | Can they figure out how to use it? | Designer | Prototype + usability test (5–8 participants). |
| **Feasibility** | Can engineering build it with what we have? | Eng Lead | Technical spike, prototype, architecture review. |
| **Viability** | Does it work for the business — sales, legal, finance, support, brand, partners? | PM + cross-functional stakeholders | Stakeholder reviews, financial model, compliance check, channel readiness. |

Skip any of these and you'll discover the risk at the worst possible time (post-launch).

## Story-based customer interviews (Torres)

Discovery insights come from **specific past behavior**, not future intent or opinions. Use story-based prompts:

> "Tell me about the last time you …"

- "Tell me about the last time you tried to cancel a subscription."
- "Walk me through what happened the morning you decided to switch."
- "Describe what you did this morning between waking up and starting work."

### Why story-based

When you ask "what would you do if X?" or "would you use this?", you get hypotheticals. People are bad at predicting their own behavior. Stories about real past behavior are the only reliable input.

### Interview cadence

- **Weekly**, not in bursts. 1–3 interviews per week sustained beats 20 in one month.
- **3–4 interviews** before drafting your first opportunity solution tree.
- **Revisit the opportunity space every 3–4 interviews** after that.

### Recruiting

- Target the segment in your outcome. Not "anyone who uses the product."
- Recruit through: in-app prompts, support team referrals, recent signups, churned customers (huge signal), email lists.
- Incentivize (gift card, donation, product credit). Time is the constraint, not money.

### Do-not-ask list

- ❌ "Would you use this?"
- ❌ "Would you pay for this?"
- ❌ "What do you think of this design?"
- ❌ "How often do you experience X?" (frequency questions invite confabulation)
- ❌ Leading questions ("Don't you find it frustrating when …?")

Use prototype tests for design feedback. Use story-based interviews for opportunity discovery.

## Opportunity Solution Trees (OST) — Torres

A visual tree that connects **outcome → opportunities → solutions → assumption tests**.

```
Outcome:        Increase first-session activation from 22% to 30%.
├─ Opportunity: "I don't know what this product does."
│  ├─ Solution: Add a 30-second product tour on first load.
│  │  ├─ Assumption test: > 60% complete the tour (smoke test).
│  │  └─ Assumption test: Activation lifts ≥ 3pp (A/B).
│  └─ Solution: Auto-load a sample dataset.
├─ Opportunity: "I don't know what to do first."
│  └─ Solution: Empty-state CTA pointing to one obvious action.
└─ Opportunity: "I tried it, but it didn't work the way I expected."
   └─ Solution: Recovery hint after the first error.
```

### Prerequisites (Torres — don't skip)

The OST is **impossible** to build well without:

1. A **theory of your target customer** and the value proposition you offer them.
2. A **clearly defined outcome** at the top (product outcome, not business or traction).
3. At least **3–4 story-based customer interviews** completed.

If any prerequisite is missing, **refuse to build the OST** and produce the missing artifact first (Lean Canvas / VPC for #1, OKR drafting for #2, interview plan for #3).

### Outcome shape (top of the tree)

Three outcome types:

| Type | Measures | Use for OST? |
|---|---|---|
| **Business outcome** | Health of the business (revenue, churn, market share). | Usually too broad; cascade down to a product outcome. |
| **Product outcome** | Customer behavior in the product or sentiment about it (activation, retention, NPS). | ✅ This is the sweet spot. |
| **Traction metric** | Adoption of a single feature. | Usually too narrow for OST. |

A good OST outcome: *"Increase the percentage of first-time users who reach the aha moment in their first session from 22% to 30%."*

### Opportunities vs solutions

An **opportunity** is a need / pain / desire. A **solution** is a thing you'd build.

**Test:** *"Is there more than one way to address this?"* If only one way, you've written a solution disguised as an opportunity. Re-frame by asking "why does the customer want that?"

Example:
- ❌ Opportunity: *"Add a pause button."* (only one way — it's a solution)
- ✅ Opportunity: *"I want to stop being charged but keep my data."* (many possible solutions: pause, downgrade, freeze, archive)

### Choosing a target opportunity

Don't try to address all opportunities at once. Pick **one**. Factors (Torres):

1. Opportunity sizing (how many customers / how often).
2. Market factors (competitive differentiation).
3. Company factors (alignment with strategy).
4. Customer factors (importance × satisfaction with current alternatives).

Note: **effort is not a factor at the opportunity level.** Effort is a property of solutions, not opportunities. Compare-and-contrast at the *solution* level instead.

### Assumption testing

For each candidate solution, list assumptions and test the riskiest first. Assumption categories:

- **Desirability** — will they want it?
- **Viability** — does it work for our business?
- **Feasibility** — can we build it?
- **Usability** — can they use it?
- **Ethical** — should we build it?

Tests escalate in cost: interviews → fake door → prototype → concierge → A/B test → beta.

## Experience-map synthesis

When you have 3–4+ interviews, synthesize into a **shared experience map**:

1. List every story you heard (one row per interview, one column per timeline step).
2. Extract opportunities (needs / pains / desires) at each step.
3. Cluster recurring opportunities.
4. Promote the clusters to top-level opportunities on your OST.

This is **messy synthesis** — embrace the "crummy first draft" mindset. The structure stabilizes after 6–8 interviews.

## Lean Canvas (Ash Maurya)

A 9-cell one-pager for a **new** product / new business model. Use when the question is "is there even a business here?" — not for incremental feature work on an existing product.

9 cells: Problem · Customer Segments · Unique Value Proposition · Solution · Channels · Revenue Streams · Cost Structure · Key Metrics · Unfair Advantage.

Template: `assets/lean-canvas.md`.

## Value Proposition Canvas (Strategyzer)

A 2-side fit assessment:

- **Customer profile** — Jobs (functional / social / emotional), Pains, Gains.
- **Value map** — Products & services, Pain relievers, Gain creators.

**Fit** = your value map addresses the highest-priority jobs / pains / gains. Strong pairing with a JTBD framing (see `jtbd.md`).

Template: `assets/value-proposition-canvas.md`.

## Anti-patterns

- ❌ **Making up opportunities.** If you didn't hear it in an interview, it's not an opportunity. Don't put it on the tree.
- ❌ **Skipping the prerequisites.** OST without interviews = fiction.
- ❌ **Sole-PM discovery.** Trio, not solo. Pull in design + eng.
- ❌ **Opportunity = solution.** Apply the "more than one way?" test.
- ❌ **Choosing solutions before testing assumptions.** Cheap to test, expensive to ship.
- ❌ **Treating discovery as a phase.** Continuous. Weekly.
- ❌ **Big-bang research.** 20 interviews in 2 weeks, then nothing for 3 months. Steady cadence beats bursts.
