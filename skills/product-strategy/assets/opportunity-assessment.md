# Opportunity assessment — <feature / product>

**Author / PM:** <name>
**Stakeholders:** <names + roles — engineering, design, finance, sales if relevant>
**Last updated:** YYYY-MM-DD
**Status:** Draft | Reviewed | Approved | Killed | Built | Deferred

---

Cagan's 10-question opportunity assessment. **Recommendation lands on one of:** Build · Discover more · Defer · Kill.

---

## 1. Exactly what problem will this solve?

<The customer problem in one paragraph. The deep durable problem, not a feature gap. If you can't name it, the assessment fails here.>

## 2. For whom do we solve it?

<Specific target persona / segment. Not "everyone".>

- **Primary persona:** <name + JTBD — link to `jtbd-job-statement.md`>
- **Secondary persona(s):** <…>

## 3. How big is the opportunity?

<Sizing — both addressable market and within-customer frequency. Cite sources.>

- **Addressable customers:** <# + how counted>
- **Frequency per customer:** <how often they'd use it>
- **Current willingness to pay** (if known): <source>
- **Revenue potential** (if estimable): <upper / lower bound + assumptions>

## 4. What alternatives exist now?

<What do customers do today instead? Direct, indirect, and status-quo competitors. Often the real competitor is "spreadsheet" or "doing nothing".>

| Alternative | Type | Strength | Weakness |
|---|---|---|---|
| <competitor A> | Direct | <…> | <…> |
| <competitor B> | Indirect | <…> | <…> |
| <spreadsheet / manual> | Alternative / status quo | <…> | <…> |

## 5. Why are we best suited to do this?

<Right to win. Why us, and not a competitor / new entrant / customer themselves?>

- <Asset / capability we have that's hard to replicate>
- <Distribution / customer access we already have>
- <Strategic alignment with vision / existing surface>

## 6. Why now?

<What changed in the world / company / customer base that makes this the right thing to do now? Not last year, not next year.>

- <External trigger — market / regulation / dependency unblock>
- <Internal trigger — capability / capacity / strategic shift>

## 7. How will we go to market?

<Brief GTM sketch. Link to `gtm-brief.md` for the full version when work commits.>

- **Motion:** PLG / SLG / hybrid / channel
- **Launch tier:** T1 / T2 / T3
- **Channels:** <…>
- **Pricing implication:** <new tier / change to existing / no change>

## 8. How will we measure success?

<Outcome metrics with thresholds and windows. Without these, "success" is whatever we want it to be afterward.>

- **Primary metric:** <name, target, window>
- **Leading indicator(s):** <name, target>
- **Guardrail / counter-metric:** <name, acceptable range>

### Kill criteria

- We will **abandon or pivot** if <metric> is not <threshold> by <date>.

### Success criteria

- We will consider this **validated** if <metric> reaches <threshold> by <date>.

## 9. What are the four risks? (Cagan)

For each risk, score H / M / L and name the mitigation.

| Risk | Score | Mitigation | Owner |
|---|---|---|---|
| **Value** — will customers want / pay for this? | H/M/L | <test or research> | PM |
| **Usability** — can they figure out how to use it? | H/M/L | <prototype test, designer review> | Designer |
| **Feasibility** — can we build it with what we have? | H/M/L | <spike, architecture review> | Eng Lead |
| **Viability** — does it work for sales / legal / finance / support / brand / channel? | H/M/L | <stakeholder review> | PM + leads |

**Suspicious pattern:** all four risks marked L. Push back and re-evaluate.

## 10. Recommendation

> **Recommendation:** Build · Discover more · Defer · Kill

**Rationale:** <one paragraph>

### If "Build"
- Linked epic / PRD: <link to PO `epic.md` or `prd-one-pager.md`>
- Target start: <date>
- Engineering owner: <name>
- Design owner: <name>

### If "Discover more"
- Specific tests proposed: <interviews / fake door / concierge / prototype / spike>
- Owner: <name>
- Target re-assessment date: <date>

### If "Defer"
- Why now is not the right time: <…>
- Trigger to re-evaluate: <condition + when>

### If "Kill"
- Why: <…>
- What we learned that we'll carry forward: <…>

---

## Decision log

| Date | Decision | Rationale | Decision-maker | Reviewers |
|---|---|---|---|---|
| YYYY-MM-DD | <…> | <…> | <name> | <names> |

## Open questions

- [ ] <Question> — owner: <name> — needed by: <date>

## Links

- Strategy: <link>
- JTBD: <link>
- OST: <link>
- Competitive teardowns: <links>
- Customer interviews / research: <link>
