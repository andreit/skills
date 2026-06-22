# Requirements Elicitation

Most stakeholder requests arrive vague. Your job before writing any artifact is to extract enough signal to draft something useful — without inventing answers the user didn't give you. **Surface ambiguity; do not paper over it.**

## The 5 Whys

When a user says "we need X", ask "why?" up to five times. Each layer moves from solution toward outcome.

> Stakeholder: "We need a dashboard."
> Why? "So managers can see team performance."
> Why? "So they can intervene when a team is struggling."
> Why? "Because struggling teams miss deadlines."
> Why? "Because we don't notice until the retro, when it's too late."
> Why? "We don't have early warning signals."

The real ask is *"give managers early warning signals when a team starts struggling"* — which is a very different artifact than "build a dashboard."

## Discovery questions (default set)

Ask the smallest subset that unblocks drafting. Don't quiz the user.

**Outcome**
- What outcome are we trying to create? (For the user, for the business.)
- How will we know this worked? (Lead and lag metrics.)
- What does *not* having this look like today?

**Users**
- Who is this for? (Specific persona / segment / role.)
- What are they trying to accomplish (the Job-to-be-Done)?
- What do they do today instead?

**Constraints**
- What's in scope? What's explicitly out of scope?
- Hard deadlines, compliance, accessibility, data-residency, brand?
- Existing systems we must integrate with or not break?

**Assumptions and risks**
- What has to be true for this to work?
- What's the riskiest assumption? (See `mvp.md`.)
- What happens if we don't build this?

**Trade-offs**
- If we could only ship one slice, what would it be?
- What's worth deferring to v2?
- Speed, polish, scope — which two?

## Jobs-to-Be-Done (JTBD) interview prompts

When the outcome is unclear, run a short JTBD-style probe (Christensen / Ulwick).

- "Tell me about the last time you tried to do *<job>*."
- "What were you using before? Why did you switch?" (Or: "Why are you still using it?")
- "What was happening in your day that made you look for a solution?"
- "What did you almost choose instead? Why didn't you?"
- "Walk me through what 'better' would look like."

The job statement form: **When [situation], I want to [motivation], so I can [outcome].**

## Stakeholder mapping (RACI quick-form)

For any non-trivial feature, name the four roles before drafting:

| Role | One person | Description |
|---|---|---|
| **R** — Responsible | The doer | Builds the thing. |
| **A** — Accountable | The single owner | Owns success. Cannot be a committee. **PO is A for the backlog.** |
| **C** — Consulted | Two-way | Provides input. Examples: design lead, security, legal. |
| **I** — Informed | One-way | Needs to know it shipped. Examples: support, marketing. |

If you cannot fill in **A** with a single name, surface that as an open question — distributed accountability is the most common reason features die.

## Surfacing implicit constraints

Stakeholders often omit constraints they consider "obvious." Probe for:

- **Regulatory / legal** — GDPR, CCPA, HIPAA, SOC 2, SOX, accessibility (WCAG 2.2 AA), age gating, export controls.
- **Brand / voice** — tone, naming, color/typography rules, banned terms.
- **Existing contracts** — vendor lock-in, SLAs the team must honor.
- **Data** — data classification, retention, residency, PII handling.
- **Performance / scale** — p95 latency budgets, peak traffic, concurrency.
- **Localization** — supported languages, RTL, currency, date formats.
- **Platforms** — browser matrix, mobile OS minimums, offline support.
- **Integration** — SSO, API contracts, webhooks, event bus, analytics.

A short prompt that surfaces most of these: *"Anything we must not break, must include, or must comply with that you haven't mentioned?"*

## Output format

Capture elicitation outputs as a short prelude to whatever artifact you're drafting:

```markdown
## Discovery summary
- **Outcome:** …
- **Primary user:** …
- **Job-to-be-done:** When …, I want …, so I can …
- **Accountable owner:** …
- **In scope / out of scope:** …
- **Riskiest assumption:** …
- **Open questions:** …
```

Then proceed to the artifact. If any field is `[TBD]`, the artifact is **not yet ready** for handoff — say so.

## Anti-patterns

- ❌ Inventing a persona, a metric, or a constraint to "complete" the spec.
- ❌ Asking 15 discovery questions when 3 would unblock drafting.
- ❌ Treating the first stakeholder answer as final — circle back after drafting.
- ❌ Letting "executive said so" close discussion without writing down the *why*.
- ❌ Hiding ambiguity in vague language ("intuitive", "scalable", "modern").
