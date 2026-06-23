# Lifecycle decisions

Every product / feature goes through a lifecycle. The PM's job is to make conscious, evidence-based decisions about **which phase a thing is in** and **what to do next**.

## The four positions

For any product / feature, place it on this 2×2:

|  | **Healthy growth** | **Declining** |
|---|---|---|
| **Strategic** | **Invest** — keep building | **Reinvent** — find a new angle or kill |
| **Non-strategic** | **Harvest** — maintain, milk revenue | **Sunset** — wind down deliberately |

The decision is which quadrant something is in. Most teams **never make this decision explicitly**, so everything defaults to "invest" — which is why product portfolios sprawl and teams thin out.

## Maintain / invest / harvest / sunset matrix

| Position | Description | Resource allocation | Examples |
|---|---|---|---|
| **Invest** | Strategic + growing | Top engineering talent, dedicated PM | New products, breakout features |
| **Maintain** | Strategic + stable; not yet declining | Modest team, mostly improvements | Mature core features still vital |
| **Harvest** | Non-strategic + still profitable | Minimum viable maintenance; raise prices | Legacy products with sticky customers |
| **Reinvent** | Strategic but declining | Deep discovery; consider a v2 from scratch | A core feature losing relevance |
| **Sunset** | Non-strategic + declining (or replaced) | Deliberate wind-down with comms + migration | Deprecated features, end-of-life products |

**The decision is the artifact.** A product portfolio with explicit position labels per item enables capacity decisions; one without becomes a graveyard.

## Sunset / End-of-Life (EOL) plans

Sunsetting is rarely glamorous and frequently necessary. A bad sunset breaks customer trust permanently; a good sunset can strengthen it.

### When to sunset

- **Usage has collapsed** — no realistic path to recovery.
- **Strategic refocus** — capability no longer fits the company direction.
- **Cost > revenue + strategic value** — the math doesn't work.
- **Better replacement exists** — internal or external.
- **Compliance / security debt** — too expensive to maintain safely.
- **Acquisition / consolidation** — overlapping with an acquired product.

### When NOT to sunset

- **Active enterprise contracts** — wait for renewal; honor commitments.
- **Critical-to-customer in regulated industries** — even small usage may be load-bearing.
- **One quarter of poor metrics** — wait for trend; don't react to noise.
- **Without a migration path** — customers need somewhere to go.

### Sunset checklist

```markdown
## Sunset readiness — <feature / product>

### Decision
- [ ] Position confirmed: sunset (not maintain or harvest).
- [ ] Strategic owner sign-off.
- [ ] Finance impact assessed (revenue lost, costs saved, contract penalties).
- [ ] Legal review for contractual obligations.

### Migration path
- [ ] Replacement identified (internal feature / external vendor / "no replacement, here's why").
- [ ] Migration tooling built (data export, API parity, scripts).
- [ ] Migration guide written.
- [ ] Beta-tested migration with 3+ customers.

### Customer comms timeline
- T-180 days: First announcement to affected customers (private + visible in app).
- T-90 days: Public deprecation notice.
- T-60 days: Personal outreach to top customers.
- T-30 days: Final reminder in product + email.
- T-7 days: Last-call notice.
- T-0: Feature disabled.
- T+30 days: Data export remains accessible.
- T+90 days (or per data-retention policy): Final data deletion.

### Internal readiness
- [ ] Sales / CS trained on the change.
- [ ] Support runbook for customer questions / objections.
- [ ] Pricing model updated if affected.
- [ ] Documentation / help center updated.
- [ ] Changelog entry.
- [ ] Post-sunset monitoring plan.

### Data
- [ ] Data-retention policy applied.
- [ ] Backups archived per retention.
- [ ] Customer-data export tested.
- [ ] Compliance sign-off (GDPR / HIPAA / SOC 2 / industry-specific).

### Rollback
- [ ] Rollback plan if sunset causes unexpected harm.
- [ ] Decision-maker named.

### Decision needed
- [ ] Final go / no-go: <name>, by <date>.
```

Use `assets/sunset-memo.md`.

### Sunset comms — what good looks like

- **Honest about why.** "We're sunsetting X because Y."
- **Specific timeline.** Not "soon" — give actual dates.
- **Concrete migration help.** "Here's the export tool, here's the guide, here's whom to email."
- **Multiple channels.** In-product, email, blog, sales / CS outreach.
- **Lead time proportional to impact.** Heavy-use features need 6+ months; minor ones 30–90 days.
- **Apology only if warranted.** Don't perform regret you don't feel; don't withhold it when you do.

### Sunset comms — what to avoid

- ❌ **Surprise sunsets.** Trust-killing.
- ❌ **Vague timelines.** Customers will assume "later" means "never" until it's too late.
- ❌ **Removing the migration path before sunset.** Forces customers to do work just to leave.
- ❌ **Buried in changelog.** Affected customers need direct outreach.
- ❌ **Sunset for cost reasons framed as "strategic refocus."** Customers can tell.
- ❌ **No replacement.** If you can't offer one, name that explicitly and apologize for it.

## Innovator's Dilemma framing (Christensen)

Clayton Christensen's *Innovator's Dilemma* observation: established products serve their existing customers well, which makes them vulnerable to disruption from below — cheaper, simpler alternatives that get good enough over time.

### When the PM should worry about disruption

- A "low-end" competitor exists serving customers you've ignored as "not big enough to matter."
- The low-end competitor is improving on the dimensions that matter to *your* mainstream customer (not just on low-end-customer dimensions).
- Your own customers start mentioning the low-end competitor in churn interviews.

### Counter-moves

- **Build the disruptor yourself** (separate team, separate brand, separate margin profile).
- **Acquire the disruptor early** (when they're still small enough).
- **Re-target the low-end yourself** with a simplified offering.
- **Move upmarket deliberately** (knowing you're vacating the low end).

The wrong move is **ignoring the disruptor** because their current segment is "not strategic." That's how categories shift while incumbents harvest themselves out of existence.

## Maintain / Harvest distinction

These look similar in practice; they're strategically different.

- **Maintain** — the product is strategic; we want it to stay healthy. Spending matches that intent (engineering for quality + small improvements, modest PM time).
- **Harvest** — the product is non-strategic but profitable. Minimum viable maintenance; raise prices over time; redirect resources to strategic bets.

The PM's job is to be **explicit** about which one. Implicit harvesting is decay disguised as success.

## Resource reallocation

A portfolio in which everything is "invest" allocates nothing. To enable real investment, something must be moved to harvest or sunset. The PM should propose this explicitly:

> "I propose we move Feature X to Harvest (was: Invest) and redirect 2 engineers + 0.5 PM to Project Y for the next two quarters. Estimated revenue risk to X: < 5% over 6 months."

Without naming what loses, "invest more in Y" is unfunded.

## Lifecycle review cadence

- **Quarterly review** — position each significant feature / product on the 2×2; reconfirm or change.
- **Annual portfolio review** — full inventory; identify sunset candidates; identify under-resourced strategic bets.
- **On trigger** — competitive move, leadership shift, market shift, regulatory change.

## Anti-patterns

- ❌ **Everything is "invest."** Portfolio sprawls; nothing gets resources to actually invest.
- ❌ **Sunset without comms.** Trust-destroying.
- ❌ **Sunset for cost reasons framed as strategy.** Customers see through it.
- ❌ **Maintaining when you should harvest.** Spending value-add resources on non-strategic work.
- ❌ **Harvesting when you should invest.** Starving a strategic asset.
- ❌ **Reinvent without distinguishing from invest.** A "reinvent" is a deep change; an "invest" is incremental. Confusing them produces neither.
- ❌ **Decision deferred indefinitely.** "We'll review next quarter" forever.
- ❌ **Ignoring low-end disruptors.** Christensen's classic warning.
