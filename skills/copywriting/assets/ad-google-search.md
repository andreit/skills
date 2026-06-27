# Google Search ad (Responsive Search Ad — RSA)

**Brief link:** <link to filled copy-brief.md>
**Ad group / theme:** <e.g. "AWS cost optimization">
**Target keywords:** <list>
**Landing page:** <URL — must message-match>
**Final URL:** <URL>

---

## Char-limit cheat sheet

| Field | Limit | Use `scripts/char-count.py google` |
|---|---|---|
| Headline (×15) | 30 chars | required |
| Description (×4) | 90 chars | required |
| Display path (×2) | 15 chars | required |

> Google's algo mixes and matches up to 3 headlines + 2 descriptions per impression. Write each variant so any 3 work together.

---

## Headlines — 15 variants

Cover multiple angles. Mark each variant with its pattern. Aim for 12+ pinnable.

| # | Headline | Chars | Pattern |
|---|---|---|---|
| 1 | <e.g. "Cut AWS Bill 40% in 30 Days"> | <…> | Outcome + number |
| 2 | <e.g. "AWS Cost Optimization Tool"> | <…> | Category + keyword |
| 3 | <e.g. "{Brand} — Auto-Rightsize EC2"> | <…> | Brand + mechanism |
| 4 | <e.g. "Tired of Your AWS Bill?"> | <…> | Question / pain |
| 5 | <e.g. "Used by Stripe & Netflix"> | <…> | Social proof |
| 6 | <e.g. "Start Free 14-Day Trial"> | <…> | CTA |
| 7 | <e.g. "Find $10k+ in AWS Savings"> | <…> | Specific number |
| 8 | <e.g. "Stop Overpaying for EC2"> | <…> | Pain-led |
| 9 | <e.g. "12,000 Teams Save Daily"> | <…> | Social proof + benefit |
| 10 | <e.g. "Auto-Rightsize EC2 Idle"> | <…> | Mechanism |
| 11 | <e.g. "AWS Audit: Free Report"> | <…> | Offer |
| 12 | <e.g. "Cut Cloud Spend in Days"> | <…> | Timeline |
| 13 | <e.g. "SOC 2 + GDPR Compliant"> | <…> | Trust |
| 14 | <e.g. "Setup in Under 10 Minutes"> | <…> | Friction-reducer |
| 15 | <e.g. "{Keyword}: How It Works"> | <…> | Informational |

> **Mix patterns.** Don't write 15 outcome-led headlines. Google will pick the wrong ones for some queries.

### Pinning (optional but useful)

| Position | Pin to | Why |
|---|---|---|
| Headline 1 | <Variant #> | <Reason — usually brand or category leadership> |
| Headline 2 | <Variant #> | <Reason — usually benefit / differentiator> |
| Headline 3 | <Variant #> | <Reason — usually CTA> |

> Don't over-pin; restricts Google's optimization. Pin only if a position must always say something specific.

---

## Descriptions — 4 variants

| # | Description | Chars | Beats |
|---|---|---|---|
| 1 | <e.g. "Cut your AWS bill 40% with automated EC2 rightsizing. Used by Stripe and Netflix. Free trial, no card."> | <…> | Outcome + proof + offer |
| 2 | <e.g. "Find $10,000+ in annual AWS savings in minutes. SOC 2 compliant. 14-day free trial. No credit card."> | <…> | Specific + trust + friction-reducer |
| 3 | <e.g. "Stop overpaying for idle EC2. Auto-rightsize across regions in one click. See your savings now."> | <…> | Pain + mechanism + CTA |
| 4 | <e.g. "Used by 12,000 teams to reduce cloud spend by 30-50%. Setup in 10 minutes. Free trial available."> | <…> | Social proof + range + low-friction |

---

## Display paths

| Path 1 | Path 2 |
|---|---|
| <e.g. "AWS-Costs"> (≤ 15) | <e.g. "Free-Trial"> (≤ 15) |

> Slug appears in the visible URL: `yourbrand.com/AWS-Costs/Free-Trial`. Make it human-readable.

---

## Sitelink extensions (4–6)

| Sitelink | Description line 1 | Description line 2 |
|---|---|---|
| <e.g. "Pricing"> | <e.g. "Plans from $0/mo"> | <e.g. "No credit card required"> |
| <e.g. "Customer Stories"> | <e.g. "Stripe cut bill 50%"> | <e.g. "Read 12 case studies"> |
| <e.g. "How It Works"> | <e.g. "Auto-rightsize EC2"> | <e.g. "Setup in 10 minutes"> |
| <e.g. "Free AWS Audit"> | <e.g. "Find savings in 5 minutes"> | <e.g. "No commitment"> |

---

## Callout extensions (10 short)

> ≤ 25 chars each. List benefits, USPs, friction-reducers.

- <"Free 14-Day Trial">
- <"No Credit Card">
- <"SOC 2 Type II">
- <"Setup in 10 Min">
- <"Used by 12,000 Teams">
- <"Cancel Anytime">
- <"99.9% Uptime SLA">
- <"24/7 Support">
- <"GDPR Compliant">
- <"Money-Back Guarantee">

---

## Structured snippet extensions

| Header | Values |
|---|---|
| <e.g. "Featured"> | <e.g. "EC2 rightsizing", "S3 lifecycle", "Reserved Instances", "Spot strategy"> |
| <e.g. "Integrations"> | <e.g. "Slack", "Datadog", "PagerDuty", "Terraform"> |

---

## Anti-patterns

- [ ] No "industry-leading" / "world-class" / "best-in-class"
- [ ] No ALL CAPS or excessive punctuation (`FREE!!!`)
- [ ] No banned Google Ads claims (medical, financial, restricted categories)
- [ ] No competitor trademarks in copy (most regions)
- [ ] No misleading countdown urgency
- [ ] No discount claims that don't match the LP
- [ ] Headlines don't all repeat the same keyword
- [ ] Descriptions aren't duplicates of headlines

---

## Compliance check

- [ ] No medical / financial / weight-loss claims without certification
- [ ] No claims that aren't on the landing page
- [ ] No competitor TMs (US: allowed in non-restricted contexts; check by region)
- [ ] Required disclosures for regulated categories
- [ ] Personal-hardship implications avoided (Google policy)

---

## Self-audit

- [ ] `scripts/char-count.py google` passes for every headline/description
- [ ] 12+ headlines across 6+ distinct patterns
- [ ] 4 descriptions covering different angles
- [ ] Display path is human-readable
- [ ] Landing page H1 message-matches at least one headline
- [ ] No banned terms
- [ ] Sitelinks + callouts populated
- [ ] Humanizer pass complete

---

## Test plan

- **Ad strength:** aim for "Good" or "Excellent" in Google Ads UI.
- **A/B at ad-group level**: run 2 RSA variants per ad group; weight 50/50; analyze after 2 weeks.
- **Metric**: CTR primary, conversion rate secondary, CPA tertiary.
- **Hand off** test design + reporting to `market-research` or growth team.
