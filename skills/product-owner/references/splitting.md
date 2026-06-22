# Story splitting

When a story is too big to fit in a sprint, or fails the **S** in INVEST, split it. Each output story must independently pass INVEST and deliver visible value — never split horizontally (UI in one story, API in another, DB in a third); that produces stories with no user-visible outcome.

## SPIDR (Richard Lawrence)

Five splitting techniques, in roughly decreasing order of safety.

### S — Spike

Split off **research** that is blocking estimation. A spike is a time-boxed investigation that produces a recommendation, not shippable code.

> Epic: *Replace the search backend.*
> Spike (3 days): *Evaluate Meilisearch vs Typesense vs OpenSearch for our 5M-document index. Output: a recommendation memo.*
> Then: stories use the result.

Use sparingly — too many spikes is a smell that discovery is happening in the wrong place.

### P — Path

Split by **flows through the feature**. Each path becomes a story.

> Epic: *Users can reset their password.*
> → *Reset password via email link.* (most common path)
> → *Reset password via SMS code.* (alt path)
> → *Reset password via security questions.* (legacy path)

Ship the most common path first.

### I — Interface

Split by **the surface the user interacts through**. Same outcome, different entry point.

> Epic: *Customers can update their billing address.*
> → *Update billing address in the web app.*
> → *Update billing address via the mobile app.*
> → *Update billing address by calling support (admin tool).*

Ship the highest-value surface first.

### D — Data

Split by **what subset of data the feature handles**.

> Epic: *Import customers from CSV.*
> → *Import name + email only.*
> → *Import addresses (with validation).*
> → *Import custom fields.*
> → *Import historical orders.*

Each story is shippable; later stories extend the schema.

### R — Rules

Split by **business rules** the feature must respect. Each rule (or rule cluster) is a story.

> Epic: *Apply discounts at checkout.*
> → *Apply a flat-percent discount code.*
> → *Apply a buy-one-get-one rule.*
> → *Apply a region-restricted discount.*
> → *Stack multiple discounts according to priority.*

The first slice teaches you what the rule engine should look like; later slices reuse the foundation.

## Other useful splits (Cohn, et al.)

### Workflow steps

Take a multi-step workflow and ship one step at a time, end-to-end. *Not* "the UI for step 1" — the full vertical for step 1, including data persistence.

> Epic: *3-step onboarding wizard.*
> → *Step 1 — collect company name; persist; show "more coming soon".*
> → *Step 2 — collect team size; persist.*
> → *Step 3 — invite teammates.*

### Happy path vs unhappy paths

Ship the happy path first. Sad-path handling becomes follow-up stories.

> Epic: *Upload a profile photo.*
> → *Upload a valid JPEG / PNG under 5 MB.* (happy)
> → *Reject oversized uploads with a helpful error.* (sad)
> → *Handle network interruption with retry.* (sad)
> → *Handle EXIF orientation, HEIC conversion, animated GIFs.* (edge)

### Simple → complex

Ship a deliberately simple version first; iterate.

> Epic: *Recommendation engine.*
> → *Show "people who bought this also bought" using last 30 days of co-purchases.* (simple)
> → *Personalize per logged-in user.* (more complex)
> → *Add seasonality weighting.* (more complex)

### Defer non-functional

Ship the feature; treat performance / scale / a11y polish as separate, follow-up stories — only if business agrees the first slice can ship without them.

> Epic: *New analytics dashboard.*
> → *Dashboard works correctly with up to 10K events / day.*
> → *Dashboard works correctly with up to 1M events / day.* (perf hardening)

⚠️ Don't defer security or accessibility AC for user-facing features. Performance often can be deferred for low-traffic v1s.

### Operations on data

Build CRUD operations as separate stories. Read often ships first.

> Epic: *Manage saved searches.*
> → *List my saved searches.* (read)
> → *Save the current search.* (create)
> → *Update an existing saved search.* (update)
> → *Delete a saved search.* (delete)

### CRUD-light vs CRUD-full

A first slice may not need full CRUD. Ship read + create; add update + delete only if user research validates the need.

## Splitting checklist

For every candidate split, confirm:

1. ✅ **Each piece is INVEST-compliant on its own.** No horizontal "API story" with no user value.
2. ✅ **Each piece is shippable independently.** Story 2 should not be required for Story 1 to deliver value.
3. ✅ **The first piece is the most valuable.** Ship the slice that learns the most or earns the most first.
4. ✅ **Total effort < original.** Splitting should reduce risk, not multiply it (some overhead is OK).
5. ✅ **A real user persona benefits from each piece.** If a piece only benefits "future stories", it's an internal task, not a story — fold it into the user-visible story or make it a spike.

## Worked example

**Epic:** *Customers can self-serve cancel their subscription.*

Original story: *As a paying customer, I want to cancel my subscription, so I can stop being billed.*

Why it's too big:
- Multiple subscription types (monthly, annual, paused).
- Refund / proration rules.
- Retention flow (offer discount before confirming).
- Reactivation within the grace period.
- Receipt / confirmation email.
- Webhook / downstream notification.

**Splits (SPIDR-driven):**

1. **Path (most-common monthly):** *As a monthly subscriber, I want to cancel my plan, so I stop being billed at the next cycle.* (No proration, no retention, sends confirmation email.)
2. **Path (annual proration):** *As an annual subscriber, I want to cancel and see the prorated refund I'll receive, so I can decide whether to cancel now or at renewal.*
3. **Rules (retention offer):** *As Acme, we want to offer cancelling users a 20% discount, so we can reduce involuntary churn.* (Add to flow after #1.)
4. **Rules (reactivation):** *As a recently-cancelled customer, I want to reactivate within 30 days without losing my data, so I can change my mind.*
5. **Interface (admin tool):** *As a support agent, I want to cancel on a customer's behalf with a reason code, so we can track support-driven churn.*
6. **Data (downstream):** *As Acme operations, we want cancellations to fire a webhook with reason + plan, so finance and CS systems stay in sync.*

Each is now sprint-sized, individually valuable, and orderable.

## Output format

When asked to split, produce:

```markdown
# Splitting: <epic title>

## Original story / epic
<text>

## Why it doesn't fit
- <reason 1 — e.g. fails S in INVEST>
- <reason 2 — e.g. mixes 3 personas>

## Proposed splits

1. **<title>** — *<one-line story>*
   - Why first: <reason>
2. **<title>** — *<one-line story>*
3. ...

## Ordering rationale
<which slice first and why; what we learn from it>

## Out of this scope (next epic candidate)
- <thing deferred>
```
