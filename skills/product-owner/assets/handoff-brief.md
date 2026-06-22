# Handoff brief: <story title>

**PO:** <name>
**Target sprint:** <number / dates>
**Last updated:** YYYY-MM-DD

<One-page brief for engineering. Goes with the story; doesn't replace it.>

## Context

<2–3 sentences. Why this story exists now. What came before it. What problem we're solving.>

## What we want

<The user story sentence, verbatim.>

> **As a** <persona>, **I want** <goal>, **so that** <benefit>.

## Why it matters

<The outcome. The metric that proves it worked.>

- **Primary metric:** <name, target, window>
- **Guardrail metric:** <name, acceptable range>

## What "done" looks like

<Link to the AC.>

- **AC:** <link to acceptance-criteria-gherkin.md or section>
- **Highest-risk scenario to verify:** <one scenario the team should pay extra attention to>

## What is NOT in scope

<Be specific. The most common reason a sprint slips is silently expanded scope.>

- <Thing 1>
- <Thing 2>
- <Adjacent capability that will be a follow-up story>

## What's negotiable

<Things the team can decide freely without consulting the PO.>

- <e.g. "Choice of date-picker library">
- <e.g. "Server-side vs client-side validation split">
- <e.g. "Exact wording of the empty-state CTA">

## What's fixed

<Hard constraints. Do NOT change without PO + stakeholder sign-off.>

- <e.g. "Must be WCAG 2.2 AA — compliance requirement">
- <e.g. "Must reuse existing auth middleware">
- <e.g. "Brand: use the new color tokens, not the legacy palette">

## Known unknowns

<Open questions and who can answer them. The engineer should ping the owner, not the PO, for these.>

- [ ] <Question> — owner: <name> — needed by: <when>
- [ ] <Question> — owner: <name> — needed by: <when>

## Dependencies

| Dependency | Owner | Status | Risk if unmet |
|---|---|---|---|
| <system / team / decision> | <name> | green/yellow/red | <impact> |

## Links

- Designs: <link>
- Related stories: <links>
- Epic: <link>
- PRD: <link>
- Persona reference: <link>
- Prior discussion / research: <links>

## PO availability during the sprint

- Standard channel: <how to reach the PO>
- Out-of-office: <dates>
- Backup PO: <name> (during out-of-office)

## Pre-handoff checklist (PO confirms before sending)

- [ ] Story passes INVEST.
- [ ] AC cover happy + sad + at least one edge.
- [ ] Non-functional constraints stated.
- [ ] Dependencies listed.
- [ ] Designs linked (or "no design needed").
- [ ] Open questions have owners.
- [ ] Story refined with team at least once.
- [ ] No implementation language in the story or AC.
- [ ] `scripts/invest-check.sh <story.md>` passes.
