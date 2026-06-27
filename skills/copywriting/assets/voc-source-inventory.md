# VoC source inventory — <segment or audience>

> Checklist for sourcing voice-of-customer material before writing copy. Lock this before drafting any asset. See `references/voice-of-customer.md` for the full mining playbook.

**Audience segment:** <named persona>
**Asset being written:** <link or description>
**Sources to gather:** ordered by signal strength

---

## Sales call recordings / transcripts

- [ ] **Available?** Yes / No / Partial
- [ ] **Owner:** <Sales ops contact>
- [ ] **Access:** <link to Gong / Chorus / Fathom / Otter>
- [ ] **Volume:** <number of calls available>
- [ ] **Filter applied:** <e.g. "Last 90 days, won deals only" / "all deals in segment X">
- [ ] **Extracted notes saved to:** <file path>

> Highest signal-strength source. Sales conversations contain real objections, decision criteria, and "why now" triggers.

---

## Support tickets / live-chat transcripts

- [ ] **Available?** Yes / No / Partial
- [ ] **Owner:** <Support team contact>
- [ ] **Access:** <link to Intercom / Zendesk / Helpscout export>
- [ ] **Volume:** <number of tickets>
- [ ] **Filter applied:** <e.g. "Pre-purchase questions only" / "Activation issues">
- [ ] **Extracted notes saved to:** <file path>

> High signal for friction points, feature requests, confusion in onboarding.

---

## Customer interviews

- [ ] **Available?** Yes / No / Partial
- [ ] **Owner:** <Research / CX team>
- [ ] **Access:** <link to research repository / Notion / Dovetail>
- [ ] **Volume:** <number of interviews>
- [ ] **Date range:** <last 6 months ideal>
- [ ] **Type:** Onboarding | Mid-life | Pre-churn | Post-churn | Win-loss
- [ ] **Extracted notes saved to:** <file path>

> High signal for jobs-to-be-done, switching triggers, transformation language.

---

## Win/loss interviews

- [ ] **Available?** Yes / No
- [ ] **Owner:** <Sales / RevOps>
- [ ] **Access:** <link>
- [ ] **Volume:** <number>
- [ ] **Win:loss ratio:** <e.g. "12 wins, 8 losses">

> Critical for objection handling and "why us vs them" framing.

---

## Cancellation / churn surveys

- [ ] **Available?** Yes / No
- [ ] **Owner:** <CS / RevOps>
- [ ] **Access:** <link to survey data export>
- [ ] **Volume:** <number of responses>
- [ ] **Date range:** <last 6–12 months>

> High signal for failure modes — promises you didn't keep, expectations you missed.

---

## Online reviews

- [ ] **G2:** <link to your category — # of reviews>
- [ ] **Capterra:** <link — # of reviews>
- [ ] **Trustpilot:** <link — # of reviews>
- [ ] **App Store / Play Store:** <link — # of reviews>
- [ ] **Product Hunt:** <link>
- [ ] **Industry-specific platforms:** <e.g. PeerSpot, Software Advice>

**Also review competitor pages:**
- [ ] **Competitor 1 G2:** <link>
- [ ] **Competitor 2 G2:** <link>
- [ ] **Competitor 3 G2:** <link>

> Medium-high signal. Negative reviews of competitors reveal their unmet needs = your positioning angles.

---

## Reddit / Hacker News / Discord / Slack communities

- [ ] **Subreddits:** <list — e.g. r/sysadmin, r/startups>
- [ ] **HN searches:** <relevant `Show HN` posts, `Ask HN`, etc.>
- [ ] **Discord / Slack communities:** <where your audience hangs out>
- [ ] **Threads / discussions found:** <link key ones>

> Medium signal. Unfiltered language, contrarian takes. Look for "I wish X did Y" / "is there a better way to Z" / "moved from A to B because" posts.

---

## Survey open-ends

- [ ] **Recent surveys?** Yes / No
- [ ] **Owner:** <Research team>
- [ ] **Access:** <link to data>
- [ ] **Sample size:** <number>
- [ ] **Open-end questions:** <which questions had open text>

> Medium signal. Self-reported but at scale. Useful for pattern detection across large samples.

---

## Social media mentions / DMs

- [ ] **Twitter / X mentions:** <link to social listening tool / search>
- [ ] **LinkedIn comments / DMs:** <relevant threads>
- [ ] **TikTok / Instagram comments:** (if consumer)
- [ ] **Direct DMs / inbox sentiment:** <patterns>

> Lower signal but unfiltered. Useful for emotional language and category vocabulary.

---

## Internal stakeholder interviews (last resort)

- [ ] **Sales reps:** <names — 2–3 minimum>
- [ ] **Customer success managers:** <names>
- [ ] **Solutions engineers:** <names>
- [ ] **Founder / product team:** <names>

> Lowest signal — internal teams know what they wish customers said, not what they actually say. Use only when external sources are unavailable.

---

## Extraction summary

After mining, document:

### Top 10 verbatim pain phrases (with sources)

1. "<verbatim>" — <source, date>
2. "<verbatim>" — <source, date>
...
10. "<verbatim>" — <source, date>

### Top 10 verbatim outcome phrases (with sources)

1. "<verbatim>" — <source, date>
...
10. "<verbatim>" — <source, date>

### Top 10 objections (with sources)

1. <objection> — referenced by <N sources>
...
10. <objection> — referenced by <N sources>

### Top 10 switching triggers (what made them act)

1. <trigger> — referenced by <N sources>
...
10. <trigger> — referenced by <N sources>

### Frequent n-grams from `scripts/voc-extract.py`

> Run `scripts/voc-extract.py <combined-text-file>` to surface high-frequency phrases.

| Phrase | Occurrences | Type (pain / outcome / objection) |
|---|---|---|
| <n-gram> | <count> | <type> |

---

## Quality check

- [ ] At least 3 sources gathered (preferably 5+)
- [ ] Mix of sales-call + review + ticket data (not just one source type)
- [ ] Date range recent (last 6–12 months for most sources)
- [ ] Source-tagged every verbatim (no untagged "I think customers say…")
- [ ] Volume sufficient for pattern detection (≥ 50 data points minimum)
- [ ] Negative + positive verbatims both captured
- [ ] Competitor sources included for positioning

---

## If you have NO VoC sources

Flag it loudly. Mark every claim in the copy as `[ASSUMPTION — verify with: <source>]`.

Then go get VoC before the next draft. The first asset can be best-guess; the next must be evidence-based.

**Fastest VoC sources to gather from scratch:**

1. **G2 / Capterra reviews** of your competitors — public, immediate, high signal.
2. **Reddit / forum search** for category terms — public, immediate.
3. **App Store / Play Store reviews** if you have an app — public, immediate.
4. **Quick sales-call review** — listen to 3–5 recent calls, take verbatims.
5. **Quick customer email** — 5-question survey to 20 customers, $25 incentive each. 48 hours.

> Even rough VoC beats no VoC. The cost of guessing is much higher than the cost of mining.
