# Positioning

Positioning answers: **what category are we in, for whom, against what alternatives, with what differentiator, why does it matter?** Done well, it's a forcing function that bounds the entire product (and the backlog).

Two complementary methods: **Geoffrey Moore** (classic; explicit comparative form) and **April Dunford** (modern; reverse-engineered from competitive alternatives).

## Geoffrey Moore form

> **For** [target customer] **who** [statement of need / opportunity], **[product name]** **is a** [product category] **that** [statement of key benefit]. **Unlike** [primary competitive alternative], **our product** [statement of primary differentiation].

Example:
> *For privacy-conscious teams who need product analytics without giving up customer data sovereignty, Acme Analytics is a self-hosted analytics platform that runs entirely on your infrastructure. Unlike SaaS analytics tools, we never see your customer data — you do.*

Slots:

1. **Target customer** — specific segment, not "everyone".
2. **Need / opportunity** — the JTBD, the unmet need (see `jtbd.md`).
3. **Category** — what shelf they put us on in their head.
4. **Key benefit** — the outcome they care about.
5. **Primary alternative** — what they'd choose if we didn't exist (often a competitor, sometimes a status-quo behavior).
6. **Differentiation** — the one thing that's different and that they care about.

## April Dunford form (*Obviously Awesome*)

Dunford argues that positioning is **reverse-engineered from competitive alternatives**. Five components:

1. **Competitive alternatives** — what would customers do if you didn't exist? (Often non-obvious — spreadsheets, manual processes, doing nothing.)
2. **Unique attributes** — features / capabilities you have that the alternatives don't.
3. **Value** — what those unique attributes *enable* for the customer.
4. **Market category** — the *best* category context to highlight your value.
5. **Target customer** — the segment for whom your value is most acute.

### Worked example

> *Customers who tried analytics tools but couldn't deploy them due to data-sovereignty constraints (legal / regulated industries) currently track everything in spreadsheets or skip product analytics entirely. **Unique attributes:** runs entirely on-premise; zero data leaves the customer's network. **Value:** they get modern product analytics without the legal / compliance battle. **Best category:** "self-hosted product analytics." **Target customer:** product teams at regulated companies (health-tech, fin-tech, gov-tech) who have failed to deploy SaaS analytics.*

### Why Dunford > Moore for new categories

If you're inventing the category, Moore's "alternative" slot collapses. Dunford's approach makes the "alternative" the focus — what *would* they do — which surfaces the real competition (often *status quo*, not another product).

## Messaging hierarchy

Once the positioning is set, derive a layered messaging hierarchy. **Same idea, different lengths.**

| Layer | Length | Use |
|---|---|---|
| **One-liner** | < 12 words | Tagline, hero, elevator pitch part 1 |
| **3-bullet pitch** | ~30 words | Sales deck, landing-page subhead |
| **Elevator pitch** | ~60 words | First 60 seconds of any call |
| **Long-form** | 1 paragraph | Sales emails, blog intro, About page |

Every layer must say the **same thing** — just at different depth. Inconsistency across layers is the #1 sign of weak positioning.

## "What we are NOT" — the most important slot

Positioning is a choice; choices have shadows. Always include:

```markdown
## What we are NOT
- We are NOT a SaaS analytics tool. (Self-hosted is the point.)
- We are NOT for early-stage startups. (Wrong segment.)
- We are NOT a BI tool. (Different category; we don't compete with Looker.)
- We are NOT cheap. (Premium pricing reflects compliance investment.)
```

Without this, the product spreads to all opportunities and dilutes everything.

## B2C vs B2B differences

### B2C positioning

- **One buyer = one user.** Positioning targets the *user's* identity / emotion / aspiration as much as the functional job.
- **Brand voice carries a lot of the weight.** The product is the proof; the brand is the framing.
- **Mass-market signaling.** Customers self-select based on what the brand says it is.
- **Examples:** Liquid Death (water for metalheads), Allbirds (sustainable shoes), Notion (a tool for "your brain").

### B2B positioning

- **Buyer ≠ user ≠ admin.** Multiple audiences with different jobs (see `jtbd.md`). The positioning must speak to all three, often in different copy.
- **Competitive alternatives are usually named products** (Salesforce, ServiceNow). Customers read positioning *as a comparison*.
- **Category claim matters a lot.** Buyers search by category; if the category doesn't exist, they can't find you.
- **Examples:** "headless CMS" (created the category to escape WordPress), "data observability" (created the category to escape generic monitoring).

A B2C product whose positioning is purely functional will feel sterile. A B2B product whose positioning is purely emotional will not survive a procurement review.

## Common positioning failures

| Failure | Symptom | Fix |
|---|---|---|
| **Wrong category** | Sales calls require 20 min of explaining what you are. | Try a different category that maps to a problem buyers already have. |
| **No alternative named** | Customers ask "but how is this different from X?" | Name X explicitly in your positioning. Don't pretend they don't exist. |
| **Feature-as-positioning** | "We have AI." (So does everyone.) | Translate the feature into *value*: what does the AI enable for *whom* that the alternatives don't? |
| **Audience too broad** | Positioning works for "everyone" → resonates with no one. | Narrow the target segment. You can always expand. |
| **Identical to competitors** | Three competitors have nearly the same positioning. | Find a true differentiator or rotate to a different competitive alternative. |
| **No "we are NOT"** | Product expands into adjacent spaces; loses identity. | Add explicit non-goals. |
| **Buzzword soup** | Strings of unfalsifiable adjectives. | Cut all adjectives; describe in concrete customer-observable terms. |

## Positioning lifecycle

Positioning **changes** when:

- A new competitor enters that re-frames the category.
- Your customer base shifts (e.g. SMB → enterprise).
- A new use case dominates revenue.
- The market matures (a 2018 positioning is rarely right in 2026).

Re-test positioning **annually** by interviewing 5 customers with: *"How would you describe what we do to a colleague who's never heard of us?"* If three customers give three different answers, your positioning isn't landing.

## Output format

Use `assets/positioning.md`. It includes:

- Moore form filled in.
- Dunford form filled in.
- Messaging hierarchy (4 layers).
- Competitive alternatives table.
- "What we are NOT".
- Open questions.

## Anti-patterns

- ❌ **Positioning by committee.** One author. Inputs welcome.
- ❌ **Internal-jargon positioning.** Customers don't say "synergize."
- ❌ **Positioning as marketing copy.** Positioning *constrains* copy; it isn't copy.
- ❌ **Positioning that's never revisited.** Annual at minimum.
- ❌ **Skipping the "alternatives" question.** What would they do if you didn't exist? Always answer this.
- ❌ **One positioning for both B2C and B2B.** Separate motions, separate framings — even if the same product.
