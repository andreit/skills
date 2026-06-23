# Artifact decision table

Use this to map a PM request to the right artifact and template. Default to the smallest artifact that answers the question; you can always escalate to a larger one.

| The user asks for … | Artifact | Template | When to use |
|---|---|---|---|
| "What's our product vision?" / "Draft a vision" | Vision memo | `assets/vision-memo.md` | 2–5 year aspirational direction; customer-centric. |
| "Draft a product strategy" / "What's our strategy?" | Strategy memo | `assets/strategy-memo.md` | Rumelt kernel: diagnosis / guiding policy / coherent actions. |
| "Write our Q3 OKRs" / "OKRs for the team" | Quarterly OKRs | `assets/okrs-quarterly.md` | 1 Objective + 3–5 KRs per team / quarter. |
| "Define our North Star metric" | North Star + inputs | `assets/north-star.md` | One product-wide metric + 3–5 input metrics + guardrails. |
| "Map our metrics" / "Build a KPI tree" | KPI tree | `assets/kpi-tree.md` | Cascade company outcome → product outcomes → team levers. |
| "Frame this as a JTBD" / "What job is the user hiring us for?" | JTBD job statement | `assets/jtbd-job-statement.md` | When you have ≥ 3 customer interviews and want a stable need framing. |
| "Plan customer interviews" | Interview plan | `assets/interview-plan.md` | Before discovery; story-based prompts, recruit criteria. |
| "Synthesize these interviews" | Experience map → opportunities | (no template; uses `references/discovery.md`) | After 3–4 interviews; produces opportunity inputs. |
| "Build an opportunity solution tree" | OST | `assets/opportunity-solution-tree.md` | After meeting Torres's 3 prerequisites: theory of customer, defined outcome, 3+ story-based interviews. |
| "Should we even build this?" | Opportunity assessment | `assets/opportunity-assessment.md` | Cagan four-risks scoring + recommendation. |
| "Should we build, buy, or partner?" | Build-vs-buy memo | `assets/build-vs-buy.md` | Multi-option decision with scoring matrix. |
| "Should we sunset feature X?" | Sunset memo | `assets/sunset-memo.md` | Usage data + replacement + comms. |
| "Compare us to competitor Y" | Competitive teardown | `assets/competitive-teardown.md` | Public-sources-only structured comparison. |
| "Write a positioning statement" | Positioning | `assets/positioning.md` | Moore + Dunford forms; messaging hierarchy. |
| "Frame pricing" / "What should we charge?" | Pricing frame | `assets/pricing-frame.md` | We *frame*; finance + sales + commercial *decide*. |
| "Draft a GTM brief" / "Plan the launch" | GTM brief | `assets/gtm-brief.md` | Tiered launch (T1 / T2 / T3) with channels, enablement, comms. |
| "Build a Lean Canvas" | Lean Canvas | `assets/lean-canvas.md` | New product / new business model; 9 cells (Maurya). |
| "Build a Value Proposition Canvas" | VPC | `assets/value-proposition-canvas.md` | Profile fit (Strategyzer); pair with JTBD. |

## When the user asks for something that isn't here

| The user asks for … | Skill / response |
|---|---|
| "Write a user story." / "Write AC." / "Split this epic." / "Rank this backlog." | Out of PM scope — that is **`product-backlog`** work. Hand off. |
| "Design a brand tracker." / "Build a needs-based segmentation + typing tool." / "Run a Van Westendorp / Gabor-Granger / conjoint pricing study." / "Run a MaxDiff on these features." / "Design a U&A study." / "Pre-test these 3 ads with n ≥ 200." / "Stand up an NPS / CSAT / CES program." / "Bias-check this survey." | Out of PM scope — these are full primary market-research studies. That is **`market-research`** work. PM *commissions* and *consumes*; MR *designs and runs*. Hand off. |
| "Estimate how long this will take." | Out of scope — Developers estimate (Scrum Guide 2020). Frame the work so it *can* be estimated; let the team do it. |
| "Write performance reviews." / "Plan the offsite." | People management — out of scope. Decline politely. |
| "Implement this." / "Deploy this." | Engineering / DevOps — use respective skills. |
| "Make me a Gantt chart." | Project management — no skill in this repo for it. |
| "Draft our company-wide strategy." | If genuinely the company's strategy (not a product's), escalate to leadership / strategy team. PM owns *product* strategy. |
| "Write the legal terms / contract." | Out of scope — legal. |
| "Write marketing copy." / "Write a blog post." | Adjacent to GTM but not PM core — defer to marketing. PM produces the *brief*, not the copy. |

## Escalation triggers (surface to user; do not invent)

Stop and ask the user to source the answer when:

- A claim needs market data we don't have (sizing, willingness-to-pay, competitor revenue, churn benchmarks).
- A pricing decision is requested without finance + sales involvement.
- A positioning shift conflicts with existing brand / company strategy.
- Sunset of a feature would breach a contract or compliance commitment.
- An OKR proposes a number with no historical baseline.
- A competitive teardown relies on non-public information.

Write these as `## Decisions needed` or `## Evidence needed` in the artifact, name the human who must answer, and **do not proceed past them without an answer**.

## Default flow when in doubt

1. Vague strategic question? → start with `references/discovery.md` (interview plan first).
2. Have evidence but no structure? → JTBD framing → OST.
3. Have outcome but no plan? → strategy memo + OKRs.
4. Have plan but no launch? → GTM brief.
5. Have product but losing? → opportunity assessment or sunset memo.

When the artifact lands, hand off to **`product-backlog`** to operationalize into a backlog.
