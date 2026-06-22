# Handoff to engineering

The "handoff" is the moment a story moves from PO ownership into the Developers' working set. Done well, it's a 10-minute conversation. Done badly, it's a 2-week clarification ping-pong that derails the sprint.

The PO's job at handoff: **make the story unambiguous, then get out of the way.**

## What engineering actually needs

When an engineer picks up a story, they need answers to roughly these questions:

1. **What outcome does the user / business want?** (The *so-that*.)
2. **Who exactly is the user?** (Specific persona, not "a user".)
3. **What does success look like, observably?** (AC, including sad + edge paths.)
4. **What's explicitly out of scope?** (Non-goals; what we'll NOT do.)
5. **What's the success metric?** (How will we know this worked in production?)
6. **What can change vs. what's fixed?** (Negotiable parts; non-negotiable constraints.)
7. **Who owns each open decision?** (So they can ping the right person, not bounce off the PO.)
8. **Where are the designs / references / related stories?** (Links, not summaries.)

If the story doesn't answer all eight, it's not ready.

## Pre-handoff checklist

Run this before sending a story to engineering refinement. Use the team's full DoR; this is the PO-side subset.

```markdown
## Pre-handoff checklist

- [ ] Story follows: As a <persona>, I want <goal>, so that <benefit>.
- [ ] Passes INVEST.
- [ ] AC cover happy + sad + at least one edge path.
- [ ] Non-functional constraints listed (perf, a11y, security) or marked N/A.
- [ ] Dependencies listed; blocking dependencies escalated.
- [ ] Designs linked (or "no design needed" stated explicitly).
- [ ] Persona named and referenced.
- [ ] Success metric named with target + window.
- [ ] Non-goals listed.
- [ ] Open questions have an owner and a needed-by date.
- [ ] No implementation language in the story or AC.
- [ ] Story refined with team at least once.
```

Run `scripts/invest-check.sh <story.md>` to automate the basic structural checks.

## The handoff brief

For non-trivial stories, draft a one-page **handoff brief** alongside the story. The brief is what engineering reads when they sit down to start work.

```markdown
# Handoff brief: <story title>

## Context
2-3 sentences: why this story exists, what came before it.

## What we want
The user story sentence.

## Why it matters
The outcome and the metric that proves it worked.

## What "done" looks like
Link to AC; call out the highest-risk scenario explicitly.

## What's NOT in scope
Numbered list. Be specific.

## What's negotiable
- <thing the team can choose freely>
- <thing the team can choose with PO consult>

## What's fixed
- <hard constraint — e.g. compliance, brand, integration contract>

## Known unknowns
- [ ] <open question> — owner: <name> — needed by: <when>

## Links
- Designs: <link>
- Related stories: <links>
- Prior discussion: <link>
- Persona reference: <link>
```

Use `assets/handoff-brief.md`.

## Facilitating backlog refinement

Backlog refinement is the recurring meeting where the team reviews upcoming stories so they're ready for future sprints. The PO **facilitates** it; the Developers **own** their understanding and estimation.

### A 45-minute refinement agenda

| Time | Activity | Owner |
|---|---|---|
| 0:00 | PO frames the upcoming work (what changed since last refinement) | PO |
| 0:05 | Walk the top 3–6 candidate stories: PO reads, team asks questions | PO + Devs |
| 0:25 | INVEST + DoR check per story; flag what's missing | Devs |
| 0:35 | Estimation (planning poker / t-shirts / #NoEstimates) for ready stories | Devs |
| 0:40 | Identify spikes / decisions needed before next sprint | All |
| 0:45 | PO assigns open-question owners; closes session | PO |

### PO behavior in refinement

- **Bring small batches.** 3–6 stories, not 30. Refinement that lasts > 1 hour produces less, not more.
- **Read out loud.** Don't make the team read silently — read the story + AC, then pause for questions.
- **Capture, don't defend.** When devs find a gap, write it down and update the story after the meeting. Don't argue.
- **Don't estimate for them.** The PO offers no story-points number.
- **Don't promise.** "I can get an answer from <person> by Friday" — never "the answer is X" if you don't know.

### Common refinement smells

- **"This story is too big" but PO splits it on the spot.** Schedule a separate split session; don't rush.
- **Endless re-walks of the same story.** It's not ready. Park it, do discovery, bring it back next refinement.
- **PO doing all the talking.** Refinement is for *team* understanding; if devs aren't asking questions, something's off (intimidation? story is unclear? meeting is too long?).
- **Estimating stories that fail INVEST.** Don't. Fix INVEST first; estimate after.

## Mid-sprint scope renegotiation

The Scrum Guide 2020 is explicit:

> During the Sprint … Scope may be clarified and renegotiated with the Product Owner as more is learned.

This is normal and healthy. The PO's job mid-sprint:

| Situation | PO action |
|---|---|
| Story is bigger than thought | Negotiate **what** to descope (don't change the **Sprint Goal**; trim AC, defer sad-path stories, etc.). |
| Story is smaller than thought | Offer the next-highest-priority story from the product backlog. |
| New information invalidates the story | Stop the work; re-write or cancel the story; if the Sprint Goal is invalidated, the PO can cancel the Sprint. |
| Stakeholder demands a change | Capture the request; bring it to refinement or next sprint planning. Do **not** inject mid-sprint without the team's consent. |
| Bug discovered in production | Triage: if it threatens the Sprint Goal, swap in. Otherwise, queue for next sprint. |

### What the PO does NOT do mid-sprint

- ❌ Add work without renegotiating something out.
- ❌ Change AC unilaterally — surface the change, let the team agree.
- ❌ Reassign developers across stories — that's the team's call.
- ❌ Demand the team work faster. Demand becomes context: the team adapts.

## Anti-patterns

- ❌ **Handoff as throwing over the wall.** Refinement is interactive; if devs only see the story when they pull it into a sprint, you've handed off too late.
- ❌ **Story has 8 AC and 0 conversations.** The PO mistook writing for refining.
- ❌ **PO mid-sprint absent.** Devs hit a question, can't get an answer for 2 days, story slips. Be available.
- ❌ **PO mid-sprint over-present.** Devs can't make a decision without PO sign-off. Empower them.
- ❌ **No "What's negotiable" section.** Devs assume *everything* is fixed and over-engineer; or assume everything is negotiable and re-scope without consulting.
- ❌ **Refinement is the PO talking at the team.** It's a working session, not a presentation.
