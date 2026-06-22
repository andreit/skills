# Competitive analysis

The PM produces **competitive teardowns** to inform strategy, positioning, GTM, and product decisions. The work is structured comparison — not opinion, not zero-sum thinking.

**Hard rules of this skill:**

1. **Public sources only.** No leaked decks, leaked internal docs, scraped private data, or any non-public information.
2. **Refuse to invent.** If a number isn't sourceable, write `[UNKNOWN — would need: <source type>]` — never make up market share, revenue, or churn for a competitor.
3. **"So what" required.** Every observation must end in an implication for *our* strategy. Pure description without implication is not analysis.

## Competitor tiers

Not every competitor is equal. Classify:

| Tier | Who | Why study them |
|---|---|---|
| **Direct** | Same product, same buyer, same JTBD | Win/loss matters most; teardown deeply |
| **Indirect** | Different product, same JTBD | Watch for category convergence |
| **Alternative** | Status quo behavior (spreadsheets, manual, doing nothing) | Often the biggest *real* competitor — especially for new categories |
| **Adjacent** | Different JTBD, same buyer | Could pivot into your space; partnership candidate |
| **Aspirational** | Different segment, what we *want* to become | Inspirational; don't over-index |

Most teardowns focus only on Direct competitors. **The biggest miss is usually the Alternative tier** — "what would they do if we didn't exist" often answers "nothing" or "a spreadsheet", and that's the harder competitor.

## Teardown structure

```markdown
# Competitive teardown: <competitor name>

**Last updated:** YYYY-MM-DD
**Tier:** Direct | Indirect | Alternative | Adjacent | Aspirational
**Author:** <name>
**Sources:** <links — all public>

## At a glance
| Field | Value |
|---|---|
| Founded | <year> |
| Headquarters | <city> |
| Employees (public) | <number + source> |
| Funding (public) | <amount + last round + date + source> |
| Revenue (public) | <if disclosed; otherwise [UNKNOWN]> |
| ARR / customers (public claims) | <quote + source> |

## Product overview
<2-3 sentences. What does it do? Who is it for?>

## Target segment
<Who do they sell to? Be specific — vertical, size, geo.>

## Positioning
<Their stated positioning, verbatim from their own site.>

## Pricing
| Tier | Price | Includes | Target buyer |
|---|---|---|---|
| <name> | <$> | <features> | <segment> |

(Cite source: pricing page URL + date checked.)

## GTM motion
- Channel(s): <PLG / SLG / hybrid / channel>
- Sales process (observable): <signup flow, demo policy, contract terms>
- Partner ecosystem (if any): <list>

## Strengths (their claims + observable)
- <Strength> — evidence: <source>
- <Strength> — evidence: <source>

## Weaknesses (observable)
- <Weakness> — evidence: <source>
- <Weakness> — evidence: <source>
(Only document what's observable. No speculation about internal dysfunction.)

## Customer signal
- Public reviews: <G2 / Capterra / Reddit / Twitter — sample quotes + ratings>
- Win/loss notes (if our team has them): <summary>

## Recent moves
- <date> — <what they shipped / announced + source>
- <date> — <what they shipped / announced + source>

## "So what" — implications for us
- Strategy implication: <one line>
- Positioning implication: <one line>
- Roadmap implication: <one line>
- Pricing implication: <one line>
- Sales / GTM implication: <one line>

## Where we win
- <Reason a buyer would pick us over them — be honest>
- <Reason>

## Where they win
- <Reason a buyer would pick them over us — be honest>
- <Reason>

## Our gap to close
- <Capability we should consider>
- <Capability we should consider>

## Open questions
- [ ] <Question> — needs: <source / further research>

## Sources (all public)
- <URL>
- <URL>
```

Use `assets/competitive-teardown.md`.

## "Where they win" — the most important section

PMs systematically under-document where competitors **win**. This is the most valuable section because:

- It surfaces real product gaps you might otherwise rationalize away.
- It informs honest sales-conversation handling ("here's what they're better at; here's what we're better at").
- It prevents over-confidence.
- It's the section that ages most usefully — gaps tend to persist longer than strengths.

A teardown with no "where they win" section is incomplete or dishonest.

## Honest competitive thinking

- **Avoid zero-sum framing.** "Competitor's loss = our gain" is rarely true at the category level. Often, both grow together.
- **Distinguish features from capabilities.** A feature is a thing; a capability is the durable underlying ability that produces multiple features.
- **Watch the slope, not the level.** A competitor with 10× your customers but flat growth is less dangerous than one at 1/10 with 5× annual growth.
- **Look for category-shifts, not feature-shifts.** A competitor reframing the category (e.g. "data observability" vs "monitoring") is more dangerous than one shipping a similar feature.
- **Customer reviews ≠ truth.** Reviews skew toward the unhappy and the bribed. Use as one signal among several.

## Sourcing rules

| Allowed | Not allowed |
|---|---|
| Public marketing site | Leaked internal docs / decks |
| Public pricing page | Pricing obtained via fake-buyer accounts in violation of TOS |
| SEC filings (10-K, 10-Q, S-1) | NDA-covered material |
| Public earnings calls | Customer-shared sensitive information without consent |
| Trade-press articles | Anonymous tips that can't be verified |
| Customer reviews (G2, Capterra, Trustpilot, Reddit) | Scraped private review data |
| Public LinkedIn / Glassdoor (with bias caveats) | Recruiter-obtained internal info |
| Job postings (often reveal roadmap) | Stolen credentials / access |
| Conference talks | Confidential ex-employee disclosures |
| Public github / changelog / docs | Reverse-engineered private APIs |

If something is gray-area, **don't use it**. Build a defensible analysis on a smaller public footprint.

## Cadence

- **Monitor monthly** — major competitors. Set up alerts (Google Alerts, RSS, changelog subscriptions).
- **Teardown quarterly** — top 3 competitors. Update existing teardowns; add new entrants.
- **Annual deep dive** — full landscape map; tier reshuffle; market shifts.
- **On trigger** — a competitor's announcement that materially affects your strategy.

## How to use a teardown

A teardown isn't useful sitting in Notion. Connect it to artifacts:

- **Positioning** → updates the "competitive alternatives" section.
- **Roadmap** → may add or de-prioritize epics.
- **Pricing** → competitive sanity check.
- **GTM** → competitor mention in sales decks; objection-handling FAQs.
- **OKRs** → competitor moves may shift quarterly targets.
- **Sunset decisions** → if a competitor crushed you in segment X, consider exiting.

## Common mistakes

- ❌ **Teardown-as-spec** ("We should match feature X"). Matching features rarely wins.
- ❌ **Made-up numbers.** If revenue / churn / customer counts aren't public, write `[UNKNOWN]`.
- ❌ **No "so what".** Description ≠ analysis.
- ❌ **Ignoring alternatives.** Spreadsheets / status quo are often the real competitor.
- ❌ **Mocking competitors.** Disrespect breeds blindness.
- ❌ **One-time teardowns.** Competitive landscape shifts; the doc must too.
- ❌ **Mistaking a sales narrative for a teardown.** Sales narratives advocate; teardowns inform.
- ❌ **Skipping "where they win."**
- ❌ **Including non-public sources.** Career-ending for the PM and legally risky for the company.

## Output

Use `assets/competitive-teardown.md`. One competitor per file. Update quarterly.
