# Sunset memo — <feature / product>

**Author / PM:** <name>
**Stakeholders:** Engineering | Sales | CS | Support | Legal | Finance
**Status:** Draft | Reviewed | Approved | In wind-down | Sunset complete
**Last updated:** YYYY-MM-DD
**Target sunset date (T-0):** YYYY-MM-DD

---

## What we are sunsetting

<One sentence: the specific feature / product / capability / SKU being sunset. Be precise — sunset of "the integrations" is too vague; "the v1 webhook system" is precise.>

## Why we are sunsetting

<Honest reason. Avoid "strategic refocus" spin if the real reason is cost. Customers can tell the difference.>

| Reason | Evidence |
|---|---|
| <Usage collapsed> | <numbers + dates + source> |
| <Strategic refocus> | <link to strategy doc> |
| <Cost > revenue + strategic value> | <financial model> |
| <Better replacement exists> | <link to replacement> |
| <Compliance / security debt> | <…> |
| <Acquisition / consolidation> | <…> |

## Why NOT to sunset (the case for keeping)

<Steelman the opposite position. If we can't articulate why someone might want this kept, we haven't really analyzed it.>

- <Reason to keep> — counter-argument: <…>
- <Reason to keep> — counter-argument: <…>

---

## Affected customers

| Segment | # customers | % of total | ARR exposure | Notable accounts |
|---|---|---|---|---|
| <tier / segment> | <N> | <%> | <$> | <…> |

### Contractual exposure

- [ ] Reviewed all active contracts for sunset-related commitments.
- [ ] No SLA / availability promises blocked by sunset.
- [ ] If commitments exist: <list with dates>.

---

## Replacement / migration path

### Replacement

<What can affected customers use instead? Be concrete.>

- **Internal replacement:** <feature name + readiness>
- **External replacement:** <vendor / open-source / build-it-themselves option>
- **No replacement:** <explicitly state this; explain why>

### Migration tooling

- [ ] Data export tool available
- [ ] API parity for any programmatic users (where applicable)
- [ ] Migration scripts / guides
- [ ] Beta-tested with 3+ customers before announcement

### Migration guide

<Link to the customer-facing migration documentation.>

---

## Customer comms timeline

| Phase | Timing | Channel | Audience | Message | Owner |
|---|---|---|---|---|---|
| **Pre-announce** | T-180 days | Personal email + in-app | Top affected accounts | Heads-up + replacement path | <CS> |
| **Public announce** | T-90 days | Blog + changelog + email | All affected | Sunset notice + migration guide | <PM> |
| **Personal outreach** | T-60 days | Email + call | Top 50 affected | Confirm migration plan | <CS> |
| **Reminder 1** | T-30 days | Email + in-app banner | All affected | Action needed by T-0 | <Marketing> |
| **Reminder 2** | T-7 days | Email + in-app | All affected | Last-call notice | <Marketing> |
| **Sunset** | T-0 | In-product | All | Feature disabled | <Engineering> |
| **Post-sunset** | T+1 day | Email | Affected | Confirmation + how to access export | <Support> |
| **Final data deletion** | T+90 days (or per retention policy) | Email | Affected | Final notice | <Compliance> |

### Comms quality bar

- [ ] Honest about *why* (don't spin cost as "strategic refocus")
- [ ] Specific dates (not "soon", not "later this year")
- [ ] Concrete migration help (tool + guide + whom to contact)
- [ ] Multiple channels (don't bury in changelog)
- [ ] Lead time proportional to impact (heavy-use → 6+ months; minor → 30–90 days)
- [ ] Apology only if warranted (and don't withhold if it is)

---

## Internal readiness

- [ ] Sales trained on the change (FAQs, objection handling)
- [ ] CS trained (top-account outreach script)
- [ ] Support trained (macros, runbook for objections)
- [ ] Marketing trained (updated copy, removed mentions on site)
- [ ] Pricing model updated if affected (e.g. tier composition)
- [ ] Documentation / help center updated (deprecation banners on relevant pages)
- [ ] Changelog entry
- [ ] Internal Slack / All-hands announcement

---

## Data handling

- [ ] Data-retention policy reviewed and applied.
- [ ] Backups archived per retention policy.
- [ ] Customer-data export tested with sample accounts.
- [ ] Compliance sign-off (GDPR / HIPAA / SOC 2 / industry-specific).
- [ ] PII handling reviewed (no leftover storage post-deletion).
- [ ] Final deletion date scheduled and automated.

---

## Rollback plan

- **Rollback signal:** if <observable harm> by <date>, we will <action>.
- **Decision-maker:** <name>.
- **Reversal cost:** <how hard is it to bring this back? Type 1 or Type 2?>

---

## Financial impact

| Item | Amount | Confidence |
|---|---|---|
| Revenue lost (annual) | <$> | <high / med / low> |
| Cost saved (annual) | <$> | <high / med / low> |
| One-time wind-down cost | <$> | <high / med / low> |
| Net annual impact | <$> | <…> |

## Strategic impact

- **Resources freed:** <people / budget / focus>
- **Reallocated to:** <strategic priority>
- **Risks:** <churn risk, brand risk, customer-trust risk>

---

## Risks

| Risk | Likelihood | Impact | Mitigation |
|---|---|---|---|
| Customer churn beyond expected | <…> | <…> | <…> |
| Negative press / social fallout | <…> | <…> | <…> |
| Migration tooling failure | <…> | <…> | <…> |
| Compliance gap during transition | <…> | <…> | <…> |

## Decision needed

- [ ] Final go / no-go: <decision-maker name>, by <date>.
- [ ] Approved by: <stakeholder names>.

## Decision log

| Date | Decision | Rationale | Decision-maker |
|---|---|---|---|
| YYYY-MM-DD | <e.g. "Proceed with sunset; chose 180-day lead time over 90-day"> | <…> | <name> |

## Open questions

- [ ] <Question> — owner: <name>

## Links

- Strategy / portfolio review: <link>
- Usage data / dashboards: <link>
- Replacement feature / vendor: <link>
- Migration guide draft: <link>
- Customer comms drafts: <link>
- Legal review: <link>
