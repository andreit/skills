# Jobs-to-be-Done (JTBD)

> *"People don't want to buy a quarter-inch drill. They want a quarter-inch hole."* — Theodore Levitt

Jobs-to-be-Done theory frames customer needs as **jobs** (the underlying progress someone is trying to make), not as products / features. Two complementary schools:

- **Clayton Christensen** (Harvard) — *"customers hire products to do a job"*; surfaced through the *milkshake* study (people "hired" milkshakes for the morning commute job).
- **Tony Ulwick** (Strategyn) — Outcome-Driven Innovation (ODI); formalized job maps and 50–150 measurable "desired outcome statements" per core job.

For most product work, the Christensen + Torres-style framing is enough. Reach for full Ulwick ODI when you're entering a new market or doing rigorous opportunity sizing.

## The job statement

**Canonical form:**

> **When** [situation], **I want to** [motivation], **so I can** [outcome].

Example:
> *When I'm rushing through my morning commute and want something filling and easy to consume one-handed, I want a snack that lasts the whole drive, so I can arrive at work satisfied and not hungry until lunch.*

Three slots:

- **Situation** — *when* in the customer's life does this happen? Time, place, emotional state, trigger.
- **Motivation** — *what* are they trying to accomplish? Functional, not solution-specific.
- **Outcome** — *why* does it matter? What changes for them?

If any slot is missing, the job is broken.

## Five job types (Ulwick)

For each customer, there are five jobs to consider:

| Job type | Who has it | Description |
|---|---|---|
| **Core functional job** | Job executor | The underlying process they're trying to get done. Why the market exists. *"Pass on life lessons to children", "Repair a rotator cuff", "Protect against a cyber attack".* |
| **Related jobs** | Job executor | Adjacent functional jobs before / during / after the core job. Solving multiple makes the product stickier. |
| **Emotional / social jobs** | Job executor | How they want to feel or be perceived doing it. *"Look like a thoughtful host", "Feel in control of my finances".* |
| **Consumption-chain jobs** | Product lifecycle support | Install, set up, store, maintain, repair, upgrade, dispose. Affects the experience even if not the core. |
| **Purchase decision job** | Buyer | What financial / performance metrics the buyer uses to decide. (Often a different person from the user in B2B.) |

Most failed products focus on the core functional job and ignore the others.

## The job map (Ulwick)

A core functional job decomposed into **steps** the customer goes through:

1. **Define** — figure out what they're trying to accomplish.
2. **Locate** — find the inputs they need.
3. **Prepare** — set up.
4. **Confirm** — verify they're ready.
5. **Execute** — do the job.
6. **Monitor** — track progress.
7. **Modify** — adjust as needed.
8. **Conclude** — finish.

For each step, capture the customer's **desired outcomes** (measurable success criteria).

### Desired-outcome statements (Ulwick)

> **Minimize / Increase** [the time / likelihood / amount of] [unit of measure] [contextual clarifier].

Examples:
- *Minimize the time it takes to verify the cleanliness of the surgical instruments.*
- *Increase the likelihood of identifying which battery cell is about to fail.*
- *Minimize the number of clicks required to send an invoice to a recurring customer.*

Properties of good desired-outcome statements:
- **Solution-free** (don't mention products).
- **Stable over time** (the job barely changes; solutions change).
- **Measurable** (verb + unit).
- **Controllable** (the team can affect it).

Typical: 50–150 outcomes per core functional job, 10–30 per consumption-chain job. For PM work, capture the top 10–20.

## Customer types (B2B especially)

The PM often serves three distinct customer types:

| Type | Role | Their job |
|---|---|---|
| **Job executor** | Uses the product to get the core job done. | Functional + emotional jobs. |
| **Product lifecycle support team** | Installs / maintains / supports the product. | Consumption-chain jobs. |
| **Buyer** | Makes the financial purchase decision. | Purchase decision job (price / ROI / contract terms). |

In B2C the customer often plays all three roles. In B2B they're usually different people with conflicting jobs (the user wants ease; the buyer wants ROI; the IT admin wants security).

A complete JTBD framing names all three — especially in B2B.

## Finding jobs (story-based interviews)

Don't invent jobs at a whiteboard. Find them by interviewing.

- "Tell me about the last time you tried to *<core job>*."
- "What were you doing before?"
- "What did you switch *from*? Why?"
- "What did you almost choose *instead*? Why didn't you?"
- "Walk me through what 'better' would look like."

The job emerges from patterns across 5–8 interviews. See `discovery.md`.

## When JTBD is overkill

JTBD shines when:
- You're entering a new market / new segment.
- You're stuck — the team keeps proposing solutions and nothing lands.
- Customers are "firing" you (churn / switching) and you don't know why.
- You're comparing products that compete *across* categories (e.g. milkshake vs. bagel — both compete for the morning commute job).

JTBD is overkill when:
- You're iterating on an existing well-understood feature.
- You already have a strong outcome metric and tight feedback loop.
- The next move is "make the existing thing faster / cheaper / more reliable" — that's optimization, not job discovery.

Reach for `discovery.md` (OST) for ongoing work; reach for JTBD when the question is structural.

## The milkshake classic

The canonical case: a fast-food chain wanted to sell more milkshakes. They added flavors, lowered prices — nothing worked. Christensen's team interviewed buyers and discovered most milkshakes were sold before 8 a.m. to commuters who "hired" the shake to:

1. Survive a boring commute (the **situation**).
2. Not feel hungry by 10 a.m. (the **motivation**).
3. Eat one-handed without making a mess (the **constraint**).

Competitors weren't other milkshakes — they were *bagels, bananas, breakfast bars, and coffee.* The improvements that worked were thicker shakes (lasted longer) and self-serve dispensers (faster line). Both came from understanding the **job**, not the **product category**.

## Output format

When asked for a JTBD framing, produce:

```markdown
# JTBD: <product / feature>

## Job statement
When <situation>, I want to <motivation>, so I can <outcome>.

## Customer type(s)
- Job executor: <persona>
- Lifecycle support: <persona> (if applicable)
- Buyer: <persona> (if different from executor)

## Related jobs
- <job 1>
- <job 2>

## Emotional / social jobs
- <how they want to feel>
- <how they want to be perceived>

## Top desired outcomes (10–20)
1. Minimize <…>
2. Increase <…>
3. ...

## Evidence
- Interview quote: "<verbatim>" — <participant ID>
- Interview quote: "<verbatim>" — <participant ID>

## Competitors for this job
<Products / services / behaviors customers "hire" today to do this job, including non-obvious alternatives.>

## Open questions
- [ ] <question> — needs: <more interviews / data / decision>
```

## Anti-patterns

- ❌ **Inventing jobs at the whiteboard.** Jobs are discovered, not designed.
- ❌ **Solution language in the job statement.** "I want to *use a Notion template*" — that's a solution. The job is "organize my recurring tasks."
- ❌ **One persona, one job.** Real customers have many jobs; rank by importance × satisfaction.
- ❌ **Ignoring emotional / social jobs.** Especially in consumer / lifestyle / status products.
- ❌ **Conflating purchase and use** in B2B. The buyer's job is different from the user's job.
- ❌ **JTBD as a one-time exercise.** Jobs are stable; *who* hires you for them changes. Revisit annually.
