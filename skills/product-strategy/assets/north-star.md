# North Star Metric — <product>

**Owner:** <PM name>
**Last updated:** YYYY-MM-DD
**Review cadence:** weekly | monthly

---

## North Star Metric (NSM)

> <One sentence — the single metric that best captures the core value this product delivers to customers.>

**Definition:** <event-level definition — exactly what counts and what doesn't>

**Current value:** <number, observed date, source>

**12-month target:** <number + rationale>

---

## Why this metric

<2–4 sentences. What customer value does this capture? When this number grows, customers benefit and the business benefits. Why not the obvious alternatives?>

### Alternatives considered (and why not)

| Candidate | Why not |
|---|---|
| Total signups | Vanity — grows trivially; doesn't capture value. |
| MAU | <too loose / not predictive of revenue / …> |
| Revenue (ARR) | Lag indicator — NSM should *drive* revenue. |
| <other> | <…> |

---

## How it's measured

| Field | Value |
|---|---|
| Event name(s) | `<event_name>` |
| Aggregation | <sum / unique users / median / …> |
| Time window | <day / week / month / N-period> |
| Edge cases | <bots filtered, self-traffic filtered, etc.> |
| Source | <data warehouse table / analytics tool> |
| Owner of instrumentation | <name> |

---

## Input metrics (drive the NSM)

<3–5 metrics that compose to the NSM. The KPI tree starts here. See `kpi-tree.md`.>

| Input metric | Current | Trend | Owner | Relationship to NSM |
|---|---|---|---|---|
| <metric 1> | <value> | <↑ / ↓ / →> | <team> | <how it drives the NSM> |
| <metric 2> | <value> | <…> | <team> | <…> |
| <metric 3> | <value> | <…> | <team> | <…> |

---

## Guardrail / counter-metrics

<Metrics that must NOT regress as we optimize the NSM. Without these, teams over-optimize one number at the cost of others (Goodhart's Law).>

| Counter-metric | Current | Threshold (must not cross) | Owner |
|---|---|---|---|
| <metric> | <value> | <threshold> | <name> |
| <metric> | <value> | <threshold> | <name> |

Examples of useful guardrails:
- **Quality** — error rate, p95 latency, crash rate.
- **Trust** — unsubscribe rate, NPS, support contact rate.
- **Cost** — cost per active user, infrastructure cost.
- **Privacy / safety** — flagged content, reported abuse.

---

## Review cadence

- **Daily** — <if applicable; e.g. dashboard tile>
- **Weekly** — <who reviews; what they decide>
- **Monthly** — <leadership review>
- **Quarterly** — <re-baselining; OKR check>

---

## Segments to watch

<NSM in aggregate can hide segment-level rot ("watermelon dashboards"). Slice by:>

- <segment dimension 1 — e.g. plan tier>
- <segment dimension 2 — e.g. cohort / signup vintage>
- <segment dimension 3 — e.g. geography>

---

## Open questions

- [ ] <Question> — owner: <name>

## Decisions log

| Date | Decision | Rationale | Owner |
|---|---|---|---|
| YYYY-MM-DD | <e.g. "Adopted X as NSM"> | <…> | <name> |
