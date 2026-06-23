# Artifact decision table

Use this to map a user request to the correct artifact and template. When in doubt, prefer the smaller artifact — you can always escalate.

| The user asks for … | Artifact | Template | When to use |
|---|---|---|---|
| "Draft a spec / brief / one-pager for …" | PRD one-pager | `assets/prd-one-pager.md` | Default for a single feature / single team / 1–4 weeks of work. |
| "Draft a PRD" (multi-team / quarter-scale) | Full PRD | `assets/prd-full.md` | Cross-team release, regulated change, large bet, or anything spanning > 1 quarter. |
| "Turn this idea into a user story" | User story | `assets/user-story.md` | Single, sprint-sized increment of value. |
| "Group these stories" or "we have a big initiative …" | Epic | `assets/epic.md` | Container for related stories that share an outcome. Always names a measurable outcome. |
| "Write acceptance criteria" | Gherkin AC | `assets/acceptance-criteria-gherkin.md` | Default for behavior. Use checklist AC for non-behavioral constraints (perf, a11y, security). |
| "Prioritize / rank / order the backlog" | Ranked backlog | `assets/backlog.md` + `scripts/backlog-prioritize.py` | Any time the team has more requests than capacity. |
| "What should be in the MVP?" | MVP definition | (embedded in PRD or standalone) | When the user has a vision and needs the smallest valuable slice. See `mvp.md`. |
| "Roadmap" | Now/Next/Later roadmap | `assets/roadmap-now-next-later.md` | Communicating direction without committing to dates. |
| "Write a Definition of Ready" | DoR checklist | `assets/definition-of-ready.md` | Team needs a shared "ready for sprint" bar. |
| "Write a Definition of Done" | DoD checklist | `assets/definition-of-done.md` | Team needs a shared "done means done" bar. |
| "Sanity-check this before I hand it to engineering" | Handoff brief | `assets/handoff-brief.md` | Final pre-sprint review of a story or small feature. |
| "Split this story / it's too big" | Split worksheet | (use SPIDR; emit multiple `user-story.md`) | Story exceeds sprint capacity or fails the **S** in INVEST. See `splitting.md`. |
| "This requirement is vague — sharpen it" | Discovery summary → artifact | `references/elicitation.md` then pick above | Always elicit before drafting. |

## When the user asks for something that isn't here

| The user asks for … | Skill / response |
|---|---|
| "Should we even build this?" | Out of PO scope — this is product strategy (PM). Tell the user this is upstream of the PO skill and offer to draft a discovery brief that *frames* the strategic question without answering it. |
| "Compare us to competitor X." | Out of PO scope — competitive analysis (PM). Decline politely. |
| "Estimate how many sprints this will take." | Out of PO scope — estimation is the Developers' accountability (Scrum Guide 2020). Offer to help **prepare** items for estimation (clear AC, split to fit a sprint). |
| "Write our OKRs." | Out of PO scope — company / org strategy. Decline politely. |
| "Define our pricing." | Out of PO scope — PM / commercial. Decline politely. |
| "Plan the launch." | Partially out — GTM is PM. The PO contributes the **release plan** (what ships when from the backlog), not the marketing plan. |
| "Schedule a stakeholder meeting." | Out of scope — operational. If `google-workspace` is loaded, that skill handles it. |
| "Implement this." | Out of scope — engineering. The PO produces the handoff brief; engineering builds. |

## Escalation triggers (raise to PM / leadership, do not invent)

Stop and surface to the user that they need a decision outside the PO's accountability when:

- The outcome itself is contested between stakeholders.
- The proposed feature would change the company's positioning or pricing.
- The feature requires a new policy decision (privacy, accessibility, legal).
- The feature affects a strategic OKR no one has defined yet.
- Two senior stakeholders disagree on the target persona.

Write these as `## Decisions needed` in the artifact, name the person who must decide, and **do not proceed past them without an answer**.
