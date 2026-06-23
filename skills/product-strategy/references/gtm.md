# Go-to-Market (GTM)

A GTM motion is **the system by which a product reaches customers and converts them to revenue.** The PM owns the *brief*; marketing / sales / CS / RevOps execute. The PM ensures the brief is coherent, tied to the product, and has measurable success criteria.

## Four GTM motions

| Motion | How customers buy | Best for | Examples |
|---|---|---|---|
| **Product-led (PLG)** | Self-serve; product is the salesperson | Horizontal tools, SMB / individual users, fast feedback loops | Notion, Linear, Figma, Vercel, Slack (originally) |
| **Sales-led (SLG)** | Outbound + qualified sales reps | Enterprise, complex deals, high ACV | Salesforce, Workday, ServiceNow |
| **Hybrid** | PLG on bottom; sales-led on top | Crossing SMB → mid-market → enterprise | Slack, Zoom, GitHub, Datadog, Vercel |
| **Channel / partner** | Indirect — resellers, MSPs, integrators | Specialized verticals, geographies | Most ERP, security tools, cloud infrastructure |

Most growing products evolve through these. Picking the wrong motion kills the product more often than the product itself.

## Launch tiers

Not every launch deserves a press release. Use tiered launches:

| Tier | Description | Example |
|---|---|---|
| **T1 — Major** | New product, new category, major rebrand. All-hands lift. | Launch the company itself. New flagship. |
| **T2 — Significant** | Major feature; significant comms investment | New billing system. AI feature. |
| **T3 — Standard** | Notable but routine; changelog + blog | New integration. Major UX improvement. |
| **T4 — Quiet** | Internal-only; just ships | Performance fix. Refactor. |

Most teams over-tier. Default to T3 unless you have evidence for higher.

## GTM brief structure

```markdown
# GTM brief: <feature / product>

## Launch tier
<T1 / T2 / T3 / T4> — rationale: <why this tier>

## Target segments
- Primary: <segment + JTBD>
- Secondary: <segment + JTBD>

## Customer value
<What does the customer get? Use the same words customers use.>

## Positioning
<One-liner; link to full positioning doc.>

## Pricing
<List price + tier placement; link to pricing-frame doc.>

## Channels
- <Channel> — what motion + expected contribution>
  Examples: Self-serve signup, AE outbound, partner referral, marketplace listing.

## Enablement assets needed
- [ ] Updated landing / pricing page
- [ ] Demo script / Loom walkthrough
- [ ] Sales deck slide(s) / one-pager
- [ ] FAQ for sales + support
- [ ] Help-center article(s)
- [ ] Support runbook for edge cases
- [ ] Internal training (sales + CS + support)

## Customer comms calendar
| Date | Channel | Audience | Owner |
|---|---|---|---|
| T-7 | Beta-customer comms | Beta cohort | <name> |
| T-3 | Sales / CS enablement | Internal | <name> |
| T-1 | Existing-customer email | Active customers | <name> |
| T-0 | Blog post + changelog + social | Public | <name> |
| T+7 | Webinar / demo | Prospects + customers | <name> |
| T+14 | Customer-success outreach to top 50 | Customers | <name> |

## Success metrics
- Primary: <metric, target, window>
- Leading: <metric, target>
- Guardrails: <metric must not regress>

## Rollback / contingency
- If <signal>, then <action>.
- Comms plan if rollback: <how we tell customers>

## Open questions / decisions needed
- [ ] <question> — owner: <name> — needed by: <date>

## Risks
- <Risk> — mitigation: <how>

## Out of scope
- <Adjacent thing we are NOT launching with this>
```

Use `assets/gtm-brief.md`.

## Launch-readiness checklist

Don't skip these. Each has burned launches.

### Product
- [ ] Feature is on production behind a flag, tested in a real production scenario.
- [ ] Performance / scale tested at expected launch traffic.
- [ ] Observability + alerts in place.
- [ ] Error budgets defined.

### Comms
- [ ] Landing / pricing page approved.
- [ ] Email comms drafted + scheduled.
- [ ] Blog post drafted + approved.
- [ ] Social posts queued.
- [ ] Changelog entry written.

### Sales / CS / Support
- [ ] Sales deck updated.
- [ ] Demo script + Loom walkthrough.
- [ ] FAQ document.
- [ ] Support runbook for edge cases.
- [ ] Internal training session held.

### Pricing / billing
- [ ] Price configured in billing system.
- [ ] Tax / invoice formatting verified.
- [ ] Discount codes prepared (if any).
- [ ] Grandfathering rules documented (if existing customers affected).

### Legal / compliance
- [ ] Terms-of-service updated if needed.
- [ ] Privacy-policy updated if data-handling changes.
- [ ] Localization complete for launch markets.

### Measurement
- [ ] Success metrics defined and instrumented.
- [ ] Dashboard live and pulling data.
- [ ] Baseline measured.
- [ ] Daily standup planned for week 1 post-launch.

## B2C vs B2B differences

### B2C launches

- **Acquisition channel matters most.** Where do you get attention?
- **Hero one-liner** carries the launch. People decide in 5 seconds.
- **Social-proof signals** (PH launches, testimonials, downloads) drive virality.
- **Influencer / creator** partnerships often more effective than paid ads.
- **App-store / Play-store** review cycles add weeks.
- **A/B test launch copy** if you have the volume.

### B2B launches

- **Sales enablement is the gating item.** If reps can't pitch it Monday, it doesn't ship.
- **Customer references** matter more than press. 2–3 named beta customers = launch credibility.
- **Procurement-friendly assets:** security questionnaire, DPA, SOC 2, SLA docs.
- **Analyst briefings** (Gartner, Forrester) if the launch is category-shaping.
- **Internal launch first** (employees), then beta customers, then GA.
- **Tier-2 expansion to existing customers** often beats new-logo acquisition for landing.

## Post-launch (the missing step)

Most teams plan to launch and then move on. **Plan the 30 / 60 / 90 day review.**

- **Day 7** — daily standup ends; weekly review begins.
- **Day 14** — first retro: what worked, what didn't, what we'd change.
- **Day 30** — success-metric checkpoint. Is the launch on track to hit its targets?
- **Day 60** — iterate based on data. Adjust comms, positioning, pricing if needed.
- **Day 90** — outcome judgment. Was this a successful launch? What's the next step?

If you can't articulate the day-90 outcome before launching, the launch is premature.

## Common GTM mistakes

- ❌ **Launching without enablement.** Reps can't sell what they don't understand.
- ❌ **Over-tiering.** T1 launch for a T3 feature wastes goodwill.
- ❌ **No customer references.** B2B launches need ≥ 2 named customers.
- ❌ **Positioning drift at launch.** Marketing rewrites the positioning to make it "punchier." Negotiate this *before* GTM, not during.
- ❌ **Single-channel launch.** Different channels reach different audiences.
- ❌ **No rollback plan.** What if the launch breaks? Who decides? How do we tell customers?
- ❌ **Vanity-metric success criteria.** "10K impressions" is not success.
- ❌ **No post-launch review.** Launch is the start of measurement, not the end.
- ❌ **Treating GTM as marketing's job alone.** The PM owns the brief; cross-functional execution.

## Output format

Use `assets/gtm-brief.md`. Hand to marketing / sales / CS / support for execution.
