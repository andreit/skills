# Roadmaps

A product roadmap communicates **direction**, not commitment to dates. The most common roadmap mistake is treating it like a Gantt chart — promising specific features on specific dates the team has no basis to predict.

## Now / Next / Later (preferred default)

A three-column roadmap that conveys priority and confidence without committing to specific dates.

```markdown
# Roadmap

## Now (this quarter — in flight)
- **<Theme>** — <one-line outcome>
  - <epic / large story currently being delivered>
  - <epic / large story currently being delivered>

## Next (next quarter — planned, not started)
- **<Theme>** — <one-line outcome>
  - <epic candidate>
  - <epic candidate>

## Later (beyond — direction, not commitment)
- **<Theme>** — <one-line outcome>

## Won't (explicitly)
- <thing we're saying no to>; revisit: <when>
```

### Why themes, not features

A theme is a **user / business outcome**; a feature is one possible solution. Roadmap by theme so:

- Engineering can suggest a better solution than the one the PO sketched.
- The team can pivot mid-quarter without breaking the published roadmap.
- Stakeholders see what value is coming, not just what code is being written.

> ❌ Feature roadmap: "Q3: Push notifications. Q4: SMS notifications. Q1: In-app messages."
> ✅ Theme roadmap: "Q3: Re-engage users who haven't logged in for 14 days. Q4: Reduce time-to-help."

The theme version survives discovery findings; the feature version doesn't.

## When to use Now / Next / Later

- Any time you're communicating priorities to stakeholders.
- Any time you'd otherwise be tempted to write specific dates.
- Quarterly business reviews (QBRs) and board updates.
- External-facing roadmap pages.

## When (rarely) to date-bound a roadmap

A few situations genuinely require dates:

- **Regulatory deadlines** — "GDPR-compliant by 2018-05-25." Date is real, not aspirational.
- **Hard external dependencies** — "Apple deprecates X on 2026-09-01."
- **Contractual commitments** — "Customer Y contract specifies delivery by Q2."
- **Marketing co-launches** — partner event, trade show, embargo.

For these, use a **date column** *only on the affected items*, not on the whole roadmap. Mark the rest as N/N/L.

## Roadmap audiences and adaptations

| Audience | Format | Detail | Cadence |
|---|---|---|---|
| **Engineering team** | Now / Next / Later, themes + candidate epics | Story-level when work approaches | Updated weekly during refinement |
| **Internal stakeholders** | Now / Next / Later, themes only | Outcome-level | Updated monthly |
| **Executives / board** | Themes mapped to OKRs / strategic goals | Outcome + leading metric | Updated quarterly |
| **External customers** | Themes only; redact internal projects | Outcome | Updated quarterly |
| **Sales / GTM** | Themes + capability dates *only* where contractually relevant | Capability-level | Updated monthly |

Never publish the engineering-team roadmap to customers. Granularity that helps the team will be misread as commitment by the outside world.

## Anti-patterns

- ❌ **Gantt-as-roadmap.** Dates the team can't predict, communicated as if they were promises. Trains stakeholders to read every roadmap as a commitment.
- ❌ **Feature lists masquerading as strategy.** "Q3: build X. Q4: build Y." With no outcome attached, this is a to-do list.
- ❌ **Roadmap as opinion of the loudest stakeholder.** Document the prioritization framework that produced the order.
- ❌ **No "Won't" column.** Saying no is the most valuable part of a roadmap. A roadmap that only lists yeses creates infinite expansion.
- ❌ **Static roadmap.** A roadmap that hasn't changed in 6 months either has perfect foresight or isn't being maintained. Almost always the latter.
- ❌ **Single roadmap for all audiences.** Different audiences need different fidelity; produce a *base* roadmap and *cuts* of it.
- ❌ **Roadmap as wish list.** "Maybe AI / blockchain / VR in Later." If it's in Later, it has to plausibly enter Next within 2–3 quarters.

## Maintenance

- Re-rank at least **monthly** as part of backlog refinement.
- Re-publish at least **quarterly** to stakeholders, even if nothing changed (so they know it's current).
- Each item carries a **last-updated date** so readers know how fresh the data is.
- Move items between columns rather than deleting them, so the team can see the history.

## Output format

Use `assets/roadmap-now-next-later.md`. The template includes:

- Header with last-updated date and primary audience.
- Three (or four, including "Won't") columns.
- Themes with bulleted candidate epics.
- A "what changed since last version" note.
- A reference to the prioritization framework that produced the order.
