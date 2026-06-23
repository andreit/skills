# <Feature name> — PRD

**Status:** Draft | Review | Approved | In flight | Shipped
**Author / PO:** <name>
**Stakeholders:** <names + roles>
**Last updated:** YYYY-MM-DD
**Linked OKR / strategic theme:** <reference>

---

## 1. Summary

<2–4 sentences. The TL;DR an exec or new team member needs to align in 30 seconds.>

## 2. Problem

<What user / business pain does this address? Who feels it, when, and how badly? Use data if available.>

### Evidence

- <Customer interview, survey, support ticket trend, analytics — link or quote.>
- <Quantified pain — e.g. "X% of trial users churn at step Y".>

## 3. Why now

<Why this quarter? What window, dependency, or signal makes this the right thing today?>

## 4. Goals

- <Outcome 1, measurable.>
- <Outcome 2, measurable.>

## 5. Non-goals

- <Thing we are explicitly NOT doing.>
- <Adjacent feature we'll consider in a follow-up.>

## 6. Personas

### Primary persona — <name>

- **Role / context:** <one line>
- **JTBD:** When <situation>, I want to <motivation>, so I can <outcome>.
- **Pain today:** <one line>
- **Tech comfort:** <one line>
- **Reference:** <link to persona library or research>

### Secondary persona — <name>

<As above; only if relevant.>

## 7. User journey

<Step-by-step flow. Annotate new steps and changed steps.>

1. <Step> — *(new / changed / unchanged)*
2. <Step>
3. <Step>

Include a flow diagram or wireframe link if helpful: <link>

## 8. Functional requirements

<Numbered list. Each is a candidate epic or story. The PO writes these; engineering will break them down further.>

1. <Requirement>
2. <Requirement>
3. <Requirement>

## 9. Non-functional requirements

| Category | Requirement |
|---|---|
| **Performance** | <e.g. "p95 latency < 500 ms for the main endpoint, 1M-row table"> |
| **Accessibility** | <e.g. "WCAG 2.2 AA on all new views"> |
| **Security** | <e.g. "All endpoints require authenticated session; data classification: PII"> |
| **Privacy / compliance** | <e.g. "GDPR data-subject access for new entities; retention: 90 days"> |
| **Localization** | <e.g. "Supported languages: en-US, en-GB, fr-FR, ja-JP"> |
| **Platforms / browsers** | <e.g. "Modern browsers + Safari 15+; mobile web; native apps deferred"> |
| **Scale** | <e.g. "Designed for 10K req/min peak"> |

## 10. Dependencies

| Dependency | Owner | Status | Risk if unmet |
|---|---|---|---|
| <System / team / vendor> | <name> | <green/yellow/red> | <impact> |

## 11. Rollout plan

- **Feature flag:** <yes/no, name, default state>
- **Cohorts:** <internal → beta → 5% → 25% → 100%>
- **Geography:** <if relevant>
- **Comms:** <blog / changelog / sales enablement / support comms>
- **Rollback plan:** <how do we turn this off if it breaks production>

## 12. Analytics / instrumentation

| Event | Trigger | Properties | Dashboard |
|---|---|---|---|
| `<event_name>` | <when fired> | <props> | <link> |

## 13. Support readiness

- [ ] Help-center articles: <list>
- [ ] On-call runbook updated
- [ ] Support escalation path defined
- [ ] Training materials for CSMs / sales

## 14. Success metrics

- **Primary:** <metric, target, window>
- **Secondary:** <metric, target, window>
- **Guardrails:** <metric, acceptable range>

How we'll evaluate: <link to dashboard / measurement plan>

## 15. Open questions

- [ ] <Question> — owner: <name> — needed by: <date>

## 16. Risks

- <Risk> — likelihood — mitigation
- <Risk> — likelihood — mitigation

## 17. Out of scope (explicit)

- <Thing>; revisit: <when>

## 18. Decisions log

| Date | Decision | Rationale | Owner |
|---|---|---|---|
| YYYY-MM-DD | <decision> | <why> | <name> |

## 19. Links

- Designs: <link>
- Engineering design doc: <link>
- Related PRDs: <links>
- Prior research: <links>
