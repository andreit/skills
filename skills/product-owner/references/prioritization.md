# Prioritization

You will be asked to "prioritize the backlog" constantly. Pick the framework that matches the user's situation; don't pick MoSCoW for everything.

## Choosing a framework

| Situation | Use | Why |
|---|---|---|
| Communicating priorities to non-technical stakeholders | **MoSCoW** | Plain English, no math. |
| Comparing many items on a level field | **RICE** | Quantitative, reproducible, single number. |
| SAFe / Lean / large-scale orgs | **WSJF** | Built for batched releases; uses cost of delay. |
| Modeling user satisfaction | **Kano** | Surfaces "delighters" vs "table stakes". |
| Quick triage on a whiteboard | **Value-vs-Effort 2×2** | Fast; minimal data. |
| Linking work back to user outcomes | **Opportunity Solution Tree** | Best for discovery, not for backlog ordering. |

You can layer them: use RICE for ordering, MoSCoW labels for executive communication, Kano to flag must-haves.

---

## MoSCoW (Must / Should / Could / Won't)

Origin: Dai Clegg (Oracle), 1994; standard in DSDM.

| Label | Meaning | Action |
|---|---|---|
| **Must** | Critical for this release. Non-negotiable. | Do first; cannot ship without it. |
| **Should** | Important; ship if at all possible. | Do if Musts complete on time. |
| **Could** | Desirable; nice-to-have. | Do only if there's slack. |
| **Won't** *(this time)* | Explicitly out of scope **for this release**. | Park for a future release; signals "no" without saying "never". |

### When to use

- Stakeholder communication.
- Release planning ("what's the minimum we ship?").
- Scope renegotiation under deadline pressure ("which Should becomes a Could?").

### Pitfalls

- **Everything becomes Must.** Cap Musts at ≤ 60% of capacity. If everything is a Must, nothing is.
- **Won't drift.** "Won't this time" silently becomes "won't ever". Date-stamp the list and re-review each release.
- **Wrong granularity.** MoSCoW labels go on stories (or larger), not on AC.

### Output shape

```markdown
| Item | Priority | Rationale |
|---|---|---|
| Cancel monthly subscription | Must | Compliance: refund window. |
| Retention discount offer | Should | Reduces churn but not a launch blocker. |
| Annual proration UI | Could | Edge case; can ship in v1.1. |
| Admin-side cancellation | Won't (this release) | Support has a manual workaround. |
```

---

## RICE (Reach × Impact × Confidence ÷ Effort)

Origin: Sean McBride / Intercom, 2017.

```
RICE score = (Reach × Impact × Confidence) / Effort
```

| Variable | Scale | Meaning |
|---|---|---|
| **Reach** | Users per time period | How many users / customers does this affect per quarter? Use real numbers (e.g. 2,500 active users). |
| **Impact** | 3 / 2 / 1 / 0.5 / 0.25 | Massive / High / Medium / Low / Minimal impact per user. |
| **Confidence** | % | How confident are you in the Reach + Impact numbers? 100% / 80% / 50%. |
| **Effort** | Person-months | Team-time required. Devs estimate; PO does not invent. |

### Worked example

| Item | Reach (Q) | Impact | Confidence | Effort (pm) | Score |
|---|---|---|---|---|---|
| Cancel monthly subscription | 2,000 | 2 | 100% | 1.0 | **4,000** |
| Retention offer flow | 600 | 2 | 50% | 1.5 | **400** |
| Annual proration UI | 200 | 1 | 80% | 0.5 | **320** |
| Reactivation within 30d | 400 | 1 | 80% | 1.0 | **320** |
| Admin-side cancellation | 100 | 1 | 100% | 0.5 | **200** |

Rank by score descending. The script `scripts/backlog-prioritize.py` computes this from a Markdown table.

### Pitfalls

- **Made-up Reach.** If you don't know it, write `[TBD]` and run a quick analytics check, don't guess.
- **Confidence inflation.** Default to 50% for anything novel.
- **Effort estimated by PO.** Don't. Ask the team.
- **Score worship.** RICE scores are a sort key, not a verdict. Always sanity-check the top 5 by gut + strategic fit.

---

## WSJF (Weighted Shortest Job First)

Origin: Don Reinertsen, "Principles of Product Development Flow"; popularized by SAFe.

```
WSJF = Cost of Delay / Job Size

Cost of Delay = User/business value + Time criticality + Risk reduction / opportunity enablement
```

Score each variable on a Fibonacci scale (1, 2, 3, 5, 8, 13, 21) **relative to the other items**. Highest WSJF goes first.

### When to use

- Large batched releases where deferral has real cost (regulatory deadlines, seasonal windows, dependency chains).
- SAFe / Lean Portfolio orgs that already speak this language.

### Pitfalls

- **Absolute Fibonacci values.** Always relative — the scale is comparative, not metric.
- **Time criticality = "the boss is asking".** It's not. Time criticality is *cost of waiting* — does the value decay over time?

---

## Kano model

Origin: Noriaki Kano, 1984. Categorizes features by how user satisfaction changes with implementation level.

| Category | Behavior | Example |
|---|---|---|
| **Must-be / Basic** | Absence causes dissatisfaction; presence is unnoticed | A login page on a SaaS app. |
| **Performance / Linear** | More is better, linearly | Sync speed, search relevance. |
| **Excitement / Delighter** | Absence is unnoticed; presence delights | Surprise birthday animation. |
| **Indifferent** | No effect either way | Most "polish" no one asked for. |
| **Reverse** | Some users want it; some hate it | "Gamification" of serious tools. |

### When to use

- Modeling user satisfaction explicitly.
- Distinguishing "table stakes" from "differentiators".
- Sanity-checking why a competitor's polished feature isn't moving the needle (it's Indifferent for your users).

Use surveys (functional + dysfunctional pair questions) to classify.

### Pitfalls

- **Excitement decays.** Today's delighter is tomorrow's basic (smartphone camera was a delighter; now it's a basic).
- **Hard to data-gather.** Often used informally; that's OK if labeled as such.

---

## Value-vs-Effort 2×2

Plot items on:

- X: Effort (low → high)
- Y: Value (low → high)

Four quadrants:

| | Low effort | High effort |
|---|---|---|
| **High value** | **Quick wins** — do first | **Big bets** — plan, scope, split |
| **Low value** | **Fill-ins** — only if slack | **Money pits** — kill |

### When to use

- 10-minute triage on a whiteboard.
- Cutting a backlog from 50 to 10 candidates before deeper scoring.

### Pitfalls

- "Value" without numbers becomes opinion. Pair with RICE for non-trivial scoring.

---

## Opportunity Solution Tree (Teresa Torres, *Continuous Discovery Habits*)

Tree structure connecting **outcome → opportunities → solutions → experiments**.

```
Outcome:           Reduce voluntary churn to < 3% monthly.
├─ Opportunity:    "I can't easily pause my subscription."
│  ├─ Solution:    Add a "pause for 30 days" flow.
│  └─ Solution:    Allow downgrading instead of cancelling.
└─ Opportunity:    "I'm not sure I'm getting value."
   ├─ Solution:    Send a usage summary email weekly.
   └─ Solution:    In-app "your savings this month" widget.
```

### When to use

- Discovery-mode work — before there's a backlog.
- Connecting backlog items back to a measurable outcome (every story should trace to an opportunity).

OST is a **discovery** tool, not a backlog-ordering tool — use it upstream of RICE / MoSCoW.

---

## Anti-patterns

- ❌ **HiPPO** — Highest Paid Person's Opinion overrides all framework outputs. (Some override is legitimate; document it.)
- ❌ **Framework theater** — running RICE just to ratify what's already decided.
- ❌ **Scoring without inputs** — RICE with made-up Reach is worse than no RICE.
- ❌ **One framework forever** — different decisions need different frameworks; don't religion-ize the tool.
- ❌ **Priority without capacity** — a "prioritized" list of 200 items with team capacity for 5/sprint is denial dressed as planning. Cut the list to a few sprints' worth.

## Output format

Whatever framework you use, produce:

```markdown
## Prioritization method
<MoSCoW / RICE / WSJF / Kano / 2×2>; rationale: <why this one>

## Ranked backlog
| Rank | Item | <method-specific columns> | Rationale |
|---|---|---|---|
| 1 | … | … | … |

## Items removed / deferred
- <item>: <why>

## Open questions / unknowns
- <thing we don't know that would change the ordering>
```

The rationale column is mandatory — a ranking without rationale is unmaintainable.
